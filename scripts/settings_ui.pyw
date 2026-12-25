"""Native lightweight Tkinter settings window for Agy Explorer Bridge (zero browser needed)."""
import tkinter as tk
from tkinter import ttk

import explorer_ctl


def main():
    cfg = explorer_ctl.load_config()

    root = tk.Tk()
    root.title("Agy Explorer Bridge · 窗口打开设置")
    root.geometry("460x265")
    root.resizable(False, False)
    root.configure(bg="#0f1420")
    root.attributes("-topmost", True)

    # Center on screen
    root.update_idletasks()
    sw, sh = root.winfo_screenwidth(), root.winfo_screenheight()
    root.geometry(f"+{(sw - 460) // 2}+{(sh - 265) // 2}")

    title = tk.Label(
        root,
        text="📂 文件管理器窗口打开方式",
        font=("Microsoft YaHei UI", 13, "bold"),
        fg="#00f0ff",
        bg="#0f1420",
    )
    title.pack(anchor="w", padx=22, pady=(18, 10))

    var = tk.StringVar(value=cfg["window_mode"])
    status_var = tk.StringVar(value="选择后自动保存，立即生效。")

    def on_change():
        explorer_ctl.save_config({"window_mode": var.get()})
        status_var.set("✅ 设置已保存，下次点击链接立即生效！")

    for key in explorer_ctl.VALID_MODES:
        rb = tk.Radiobutton(
            root,
            text=explorer_ctl.MODE_LABELS[key],
            variable=var,
            value=key,
            command=on_change,
            font=("Microsoft YaHei UI", 9),
            fg="#e6eef8",
            bg="#0f1420",
            selectcolor="#1a2438",
            activebackground="#172033",
            activeforeground="#00f0ff",
            anchor="w",
            padx=6,
            pady=5,
        )
        rb.pack(fill="x", padx=22, pady=2)

    status = tk.Label(
        root,
        textvariable=status_var,
        font=("Microsoft YaHei UI", 9),
        fg="#84a0bf",
        bg="#0f1420",
    )
    status.pack(anchor="w", padx=24, pady=(12, 8))

    btn = tk.Button(
        root,
        text="完成并关闭",
        command=root.destroy,
        font=("Microsoft YaHei UI", 10, "bold"),
        bg="#00f0ff",
        fg="#06121b",
        activebackground="#5ff8ff",
        relief="flat",
        padx=18,
        pady=6,
        cursor="hand2",
    )
    btn.pack(pady=(2, 12))

    root.mainloop()


if __name__ == "__main__":
    main()
