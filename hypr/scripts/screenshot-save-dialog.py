#!/usr/bin/env python3
"""撮影したスクリーンショットのプレビューと保存先入力を行うダイアログ.

使い方:
    screenshot-save-dialog.py IMAGE DEFAULT_DIR DEFAULT_NAME

保存先のフルパスを標準出力に返す。キャンセル時は終了コード1。
"""
import os
import sys

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, Gio, GLib, Gtk  # noqa: E402

APP_ID = "com.rogawa.ScreenshotSaveDialog"
MAX_W, MAX_H = 800, 450  # プレビューの最大サイズ

# Vimのカラースキームを参考にした簡易スタイル
CSS = """
/* Vimのカラースキーム(assets/palet.lua)を参考にした配色 */
window {
    background-color: #212234; /* mono[6] */
    color: #cdd6f4;            /* fg */
}
label { color: #cdd6f4; }
label.dim { color: #818294; }  /* mono[0] */
label.title { font-size: 1.2rem; font-weight: bold; color: #7ca0f3; } /* blue */
label.error { color: #f38ba8; }
label.warn { color: #f9e2af; }

.preview {
    background-color: #111224; /* mono[7] */
    border: 1px solid #313244;
    border-radius: 10px;
    padding: 4px;
}

entry {
    background-color: #313244;
    background-image: none;
    color: #cdd6f4;
    border: 1px solid #515264;
    border-radius: 8px;
    padding: 6px 8px;
    min-height: 24px; /* ボタンと高さを揃える */
    box-shadow: none;
}
entry:focus {
    border-color: #7ca0f3;
    box-shadow: 0 0 0 2px rgba(124, 160, 243, 0.35);
}
/* 選択文字はVimのVisualと同じ色に */
entry > text > selection,
entry > text > selection:focus-within,
entry selection {
    /* 選択範囲が分かるグレー */
    background-color: #616274;
    background-image: none;
    color: #f0f0f0;
    border-radius: 3px;
}

button {
    background-color: #313244;
    background-image: none;
    color: #cdd6f4;
    border: 1px solid #515264;
    border-radius: 8px;
    padding: 6px 16px;
    min-height: 24px;
    box-shadow: none;
    text-shadow: none;
}
button:hover { background-color: #414254; }
button:active { background-color: #515264; }
button:focus { box-shadow: 0 0 0 2px rgba(124, 160, 243, 0.35); }
button label { color: #cdd6f4; }

/* Primary(保存)はVimの青 */
button.suggested-action {
    background-color: #7ca0f3;
    border-color: #7ca0f3;
    color: #111224;
    font-weight: bold;
}
button.suggested-action:hover { background-color: #6c90e3; }
button.suggested-action label { color: #111224; }

/* 参照は保存と同じPrimaryカラー */
button.secondary {
    background-color: #7ca0f3;
    border-color: #7ca0f3;
    color: #111224;
    font-weight: bold;
}
button.secondary:hover { background-color: #6c90e3; }
button.secondary label { color: #111224; }
""".encode()


def build_preview(image_path):
    """画像を読み込み、最大サイズに収めた Gtk.Picture を返す."""
    try:
        texture = Gdk.Texture.new_from_filename(image_path)
    except GLib.Error:
        return None

    scale = min(MAX_W / texture.get_width(), MAX_H / texture.get_height(), 1.0)
    width = max(1, int(texture.get_width() * scale))
    height = max(1, int(texture.get_height() * scale))

    picture = Gtk.Picture.new_for_paintable(texture)
    picture.set_content_fit(Gtk.ContentFit.CONTAIN)
    picture.set_can_shrink(True)
    picture.set_size_request(width, height)
    return picture


def main():
    if len(sys.argv) < 4:
        print("usage: screenshot-save-dialog.py IMAGE DEFAULT_DIR DEFAULT_NAME", file=sys.stderr)
        return 2

    image_path = sys.argv[1]
    default_dir = sys.argv[2]
    default_name = sys.argv[3]

    app = Gtk.Application(application_id=APP_ID, flags=Gio.ApplicationFlags.NON_UNIQUE)
    state = {"path": None, "pending": None}

    def show_error(status_label, text):
        status_label.set_visible(True)
        status_label.set_text(text)
        status_label.remove_css_class("dim")
        status_label.remove_css_class("warn")
        status_label.add_css_class("error")

    def on_activate(application):
        win = Gtk.ApplicationWindow(application=application, title="スクリーンショットを保存")
        win.set_default_size(860, 680)

        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), provider, 900
        )

        root = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        for side in ("top", "bottom", "start", "end"):
            getattr(root, f"set_margin_{side}")(10)
        win.set_child(root)

        title = Gtk.Label(label="スクリーンショットを保存", xalign=0)
        title.add_css_class("title")
        root.append(title)

        # プレビュー
        preview_box = Gtk.Box()
        preview_box.add_css_class("preview")
        preview_box.set_halign(Gtk.Align.CENTER)
        picture = build_preview(image_path)
        if picture is not None:
            preview_box.append(picture)
        else:
            preview_box.append(Gtk.Label(label="プレビューを読み込めません", css_classes=["error"]))
        root.append(preview_box)

        # 入力フォーム
        grid = Gtk.Grid(column_spacing=10, row_spacing=8)
        grid.set_hexpand(True)
        root.append(grid)

        name_label = Gtk.Label(label="ファイル名", xalign=0)
        name_label.add_css_class("dim")
        name_entry = Gtk.Entry(text=default_name, hexpand=True)
        grid.attach(name_label, 0, 0, 1, 1)
        grid.attach(name_entry, 1, 0, 1, 1)

        dir_label = Gtk.Label(label="保存先", xalign=0)
        dir_label.add_css_class("dim")
        dir_entry = Gtk.Entry(text=default_dir, hexpand=True)
        browse_button = Gtk.Button(label="参照")
        browse_button.add_css_class("secondary")
        dir_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6, hexpand=True)
        dir_box.append(dir_entry)
        dir_box.append(browse_button)
        grid.attach(dir_label, 0, 1, 1, 1)
        grid.attach(dir_box, 1, 1, 1, 1)

        status_label = Gtk.Label(label="", xalign=0)
        status_label.add_css_class("dim")
        status_label.set_wrap(True)
        status_label.set_visible(False)  # エラー時だけ表示
        root.append(status_label)

        # ボタン
        button_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        button_box.set_halign(Gtk.Align.END)
        button_box.set_valign(Gtk.Align.END)
        button_box.set_vexpand(True)
        cancel_button = Gtk.Button(label="キャンセル")
        save_button = Gtk.Button(label="保存")
        save_button.add_css_class("suggested-action")
        button_box.append(cancel_button)
        button_box.append(save_button)
        root.append(button_box)

        def finish():
            state["path"] = None
            win.close()

        def complete_save(path):
            state["path"] = path
            win.close()

        def do_save():
            name = name_entry.get_text().strip()
            folder = os.path.expanduser(dir_entry.get_text().strip())
            if not name:
                show_error(status_label, "ファイル名を入力してください")
                return
            if "/" in name:
                show_error(status_label, "ファイル名に / は使えません")
                return
            if not folder or not os.path.isdir(folder):
                show_error(status_label, "保存先のディレクトリが存在しません")
                return
            if not name.lower().endswith(".png"):
                name += ".png"
            path = os.path.join(folder, name)
            if os.path.exists(path) and state.get("pending") != path:
                # 既存ファイルがある場合は、もう一度保存を押すと上書きする
                state["pending"] = path
                status_label.set_visible(True)
                status_label.remove_css_class("dim")
                status_label.remove_css_class("error")
                status_label.add_css_class("warn")
                status_label.set_text(f"{path} は既に存在します。もう一度「保存」で上書きします")
                save_button.set_label("上書き保存")
                return
            complete_save(path)

        def on_browse(button):
            dialog = Gtk.FileDialog(title="保存先を選択")
            try:
                dialog.set_initial_folder(Gio.File.new_for_path(os.path.expanduser(dir_entry.get_text())))
            except GLib.Error:
                pass

            def on_folder(dlg, result):
                try:
                    folder = dlg.select_folder_finish(result)
                except GLib.Error:
                    return
                if folder is not None:
                    dir_entry.set_text(folder.get_path())

            dialog.select_folder(win, None, on_folder)

        def on_key(controller, keyval, keycode, modifiers):
            if keyval == Gdk.KEY_Escape:
                finish()
                return True
            return False

        key_controller = Gtk.EventControllerKey()
        key_controller.connect("key-pressed", on_key)
        win.add_controller(key_controller)

        def reset_pending(*_args):
            if state.get("pending"):
                state["pending"] = None
                save_button.set_label("保存")
                status_label.set_visible(False)
                status_label.remove_css_class("warn")
                status_label.add_css_class("dim")

        name_entry.connect("changed", reset_pending)
        dir_entry.connect("changed", reset_pending)
        cancel_button.connect("clicked", lambda _b: finish())
        save_button.connect("clicked", lambda _b: do_save())
        browse_button.connect("clicked", on_browse)
        name_entry.connect("activate", lambda _e: do_save())
        dir_entry.connect("activate", lambda _e: do_save())

        win.present()

        def focus_name_entry():
            # 実体化後でないと選択が反映されないことがある
            name_entry.grab_focus()
            stem_length = len(default_name.rsplit(".", 1)[0]) if "." in default_name else len(default_name)
            name_entry.select_region(0, stem_length)
            return False

        GLib.timeout_add(150, focus_name_entry)

    app.connect("activate", on_activate)
    app.run([])

    if state["path"]:
        print(state["path"], flush=True)
        return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
