// herdr の Agent サイドバーにサブエージェントの状態を表示する OpenCode V2 プラグイン。
// サーバーのイベントストリームで子セッションの状態を親セッション（root）単位に集計し、
// その root を表示している herdr ペインへ metadata トークン "subagents" を報告する。
import net from "node:net";

const SOURCE = "opencode:subagents";
const TOKEN = "subagents";
const ACTIVE_TTL_MS = 60 * 60 * 1000; // 実行中は状態イベントで更新される前提の長めのTTL
const DONE_TTL_MS = 15 * 1000; // 全員 idle になったら15秒で自然に消す
const MAX_LENGTH = 80; // herdr のトークン値上限に合わせる
const TIMEOUT_MS = 500;

// 購読するイベント（子セッションの状態変化と生成・削除だけ）
const EVENT_TYPES = [
    "session.created",
    "session.deleted",
    "session.status",
    "session.idle",
    "session.execution.started",
    "session.execution.succeeded",
    "session.execution.failed",
    "session.execution.interrupted",
    "permission.asked",
    "permission.replied",
    "form.created",
    "form.replied",
    "form.cancelled",
];

// プラグインはロケーションごとに複数回ロードされるため、状態は globalThis で共有し、
// 最新の1インスタンスだけがイベントを購読する（重複報告と reload 時の購読消失を防ぐ）
const GLOBAL_KEY = Symbol.for("opencode.plugin.herdr-subagent-progress.v2");
const shared = (globalThis[GLOBAL_KEY] ??= {
    // 子セッション id -> { parentID, agent, state }
    children: new Map(),
    // root セッションID -> 最後に報告した値（未報告は undefined）
    lastReported: new Map(),
    reportSeq: Date.now() * 1000,
    queue: Promise.resolve(),
    // 最新の購読を識別するトークンと、その中断用コントローラ
    token: null,
    controller: null,
});

const STATE_ORDER = { blocked: 0, working: 1, idle: 2 };

function nextSeq() {
    shared.reportSeq += 1;
    return shared.reportSeq;
}

// herdr ソケットへ1リクエスト送り、応答の result を返す（失敗時は null）
function herdrRequest(method, params) {
    const socketPath = process.env.HERDR_SOCKET_PATH;
    if (!socketPath) return Promise.resolve(null);

    const socketEndpoint =
        process.platform === "win32" ? `\\\\.\\pipe\\${socketPath}` : socketPath;
    const request = {
        id: `${SOURCE}:${Date.now()}:${Math.floor(Math.random() * 1_000_000)
            .toString()
            .padStart(6, "0")}`,
        method,
        params,
    };

    return new Promise((resolve) => {
        const client = net.createConnection(socketEndpoint);
        let buffer = "";
        let settled = false;

        const finish = (value) => {
            if (settled) return;
            settled = true;
            clearTimeout(timer);
            client.destroy();
            resolve(value);
        };
        const timer = setTimeout(() => finish(null), TIMEOUT_MS);
        timer.unref?.();

        client.on("connect", () => {
            try {
                client.write(`${JSON.stringify(request)}\n`);
            } catch {
                finish(null);
            }
        });
        client.on("data", (chunk) => {
            buffer += chunk.toString("utf8");
            const newline = buffer.indexOf("\n");
            if (newline === -1) return;
            try {
                const message = JSON.parse(buffer.slice(0, newline));
                finish(message?.id === request.id ? (message.result ?? null) : null);
            } catch {
                finish(null);
            }
        });
        client.on("error", () => finish(null));
        client.on("end", () => finish(null));
        client.on("close", () => finish(null));
    });
}

function findRoot(sessionID) {
    let current = sessionID;
    const seen = new Set();
    while (shared.children.has(current) && !seen.has(current)) {
        seen.add(current);
        current = shared.children.get(current).parentID;
    }
    return current;
}

function childList(rootID) {
    const result = [];
    for (const [id, child] of shared.children) {
        if (findRoot(id) === rootID) result.push({ id, ...child });
    }
    return result;
}

function summaryFor(rootID) {
    const list = childList(rootID);
    if (list.length === 0) return null;
    list.sort((a, b) => (STATE_ORDER[a.state] ?? 9) - (STATE_ORDER[b.state] ?? 9));
    const text = list.map((child) => `${child.agent}: ${child.state}`).join(", ");
    return text.length > MAX_LENGTH ? `${text.slice(0, MAX_LENGTH - 1)}…` : text;
}

async function reportForRoot(rootID) {
    const summary = summaryFor(rootID);
    if (summary === shared.lastReported.get(rootID)) return;

    const list = await herdrRequest("agent.list", {});
    const agents = Array.isArray(list?.agents) ? list.agents : [];
    const paneID = agents.find(
        (agent) => agent?.agent_session?.value === rootID && agent?.pane_id,
    )?.pane_id;
    if (!paneID) return;

    const params = {
        pane_id: paneID,
        source: SOURCE,
        tokens: { [TOKEN]: summary },
        seq: nextSeq(),
    };
    if (summary !== null) {
        const active = childList(rootID).some((child) => child.state !== "idle");
        params.ttl_ms = active ? ACTIVE_TTL_MS : DONE_TTL_MS;
    }

    const result = await herdrRequest("pane.report_metadata", params);
    if (result !== null) shared.lastReported.set(rootID, summary);
}

function enqueueReport(rootID) {
    shared.queue = shared.queue.then(() => reportForRoot(rootID)).catch(() => {});
}

function updateChildState(sessionID, state) {
    const child = shared.children.get(sessionID);
    if (!child || child.state === state) return;
    child.state = state;
    enqueueReport(findRoot(sessionID));
}

// V2 イベント（{ type, data }）を解釈して子セッションの状態を更新する
function observeEvent(event) {
    const type = event?.type;
    const data = event?.data ?? {};
    const sessionID =
        typeof data.sessionID === "string" && data.sessionID
            ? data.sessionID
            : typeof data.form?.sessionID === "string" && data.form.sessionID
              ? data.form.sessionID
              : undefined;

    if (type === "session.created") {
        if (data.sessionID && data.parentID && !shared.children.has(data.sessionID)) {
            shared.children.set(data.sessionID, {
                parentID: data.parentID,
                agent: data.agent ?? "subagent",
                state: "working",
            });
            enqueueReport(findRoot(data.sessionID));
        }
        return;
    }

    if (type === "session.deleted") {
        if (sessionID && shared.children.has(sessionID)) {
            const rootID = findRoot(sessionID);
            shared.children.delete(sessionID);
            enqueueReport(rootID);
        }
        return;
    }

    if (!sessionID || !shared.children.has(sessionID)) return;

    switch (type) {
        case "session.status":
            updateChildState(sessionID, data.status?.type === "idle" ? "idle" : "working");
            break;
        case "session.idle":
        case "session.execution.succeeded":
        case "session.execution.failed":
        case "session.execution.interrupted":
            updateChildState(sessionID, "idle");
            break;
        case "session.execution.started":
        case "permission.replied":
        case "form.replied":
        case "form.cancelled":
            updateChildState(sessionID, "working");
            break;
        case "permission.asked":
        case "form.created":
            updateChildState(sessionID, "blocked");
            break;
        default:
            break;
    }
}

export default {
    id: "herdr.subagent-progress",
    setup(ctx) {
        if (!process.env.HERDR_SOCKET_PATH) return;

        // 複数回の setup や reload では、最新の購読だけを残す（古い購読は止める）
        const token = Symbol("herdr-subagent-progress-subscription");
        shared.token = token;
        shared.controller?.abort();
        const controller = new AbortController();
        shared.controller = controller;

        void (async () => {
            try {
                const stream = ctx.event.subscribe({
                    types: EVENT_TYPES,
                    signal: controller.signal,
                });
                for await (const event of stream) {
                    observeEvent(event);
                }
            } catch {
                // abort や購読終了は無視する
            }
        })();

        return () => {
            // 自分が最新の購読のときだけ止める（後続の setup が張った購読は残す）
            if (shared.token !== token) return;
            shared.token = null;
            shared.controller = null;
            controller.abort();
        };
    },
};
