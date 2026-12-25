"""Shared config, token, and Explorer window controller for Agy Explorer Bridge."""
import json
import os
import secrets
import subprocess
import urllib.parse

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
TOKEN_FILE = os.path.join(BASE_DIR, "token.txt")
CONFIG_FILE = os.path.join(BASE_DIR, "config.json")
PS_SCRIPT = os.path.join(BASE_DIR, "reveal_explorer.ps1")

VALID_MODES = ("reuse_any", "reuse_same", "new_window")
MODE_LABELS = {
    "reuse_any": "单窗口复用（推荐：始终在已有窗口内跳转，桌面最整洁）",
    "reuse_same": "同目录复用（同一目录切回原窗口，新目录才开新窗口）",
    "new_window": "每次新开窗口（总是新建独立文件管理器窗口）",
}


def load_or_create_token() -> str:
    if os.path.exists(TOKEN_FILE):
        tok = open(TOKEN_FILE, "r", encoding="utf-8").read().strip()
        if len(tok) >= 16:
            return tok
    tok = secrets.token_hex(16)
    with open(TOKEN_FILE, "w", encoding="utf-8") as f:
        f.write(tok)
    return tok


def load_config() -> dict:
    cfg = {"window_mode": "reuse_any"}
    if os.path.exists(CONFIG_FILE):
        try:
            data = json.load(open(CONFIG_FILE, "r", encoding="utf-8"))
            if isinstance(data, dict) and data.get("window_mode") in VALID_MODES:
                cfg["window_mode"] = data["window_mode"]
        except Exception:
            pass
    return cfg


def save_config(cfg: dict) -> dict:
    mode = cfg.get("window_mode", "reuse_any")
    if mode not in VALID_MODES:
        mode = "reuse_any"
    out = {"window_mode": mode}
    with open(CONFIG_FILE, "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=2)
    return out


def reveal_in_explorer(raw_path: str, mode_override: str | None = None) -> tuple[bool, str, str]:
    if not raw_path:
        return False, "", "缺少 path 参数"

    cleaned = raw_path.strip().strip('"').strip("'")
    if cleaned.lower().startswith("file:///"):
        cleaned = urllib.parse.unquote(cleaned[8:])
    elif cleaned.lower().startswith("file://"):
        cleaned = urllib.parse.unquote(cleaned[7:])

    norm = os.path.normpath(cleaned)
    if not os.path.isabs(norm):
        return False, norm, "仅支持绝对路径"

    fallback_msg = ""
    if not os.path.exists(norm):
        parent = os.path.dirname(norm)
        if parent and os.path.isdir(parent):
            norm = parent
            fallback_msg = "（原文件不存在，已打开父目录）"
        else:
            return False, norm, "路径不存在"

    cfg = load_config()
    mode = mode_override if mode_override in VALID_MODES else cfg["window_mode"]

    flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
    if mode == "new_window":
        if os.path.isdir(norm):
            subprocess.Popen(["explorer.exe", norm], shell=False)
        else:
            subprocess.Popen(["explorer.exe", f"/select,{norm}"], shell=False)
        return True, norm, f"已新开文件管理器窗口{fallback_msg}"

    try:
        res = subprocess.run(
            [
                "powershell.exe",
                "-NoProfile",
                "-ExecutionPolicy",
                "Bypass",
                "-WindowStyle",
                "Hidden",
                "-File",
                PS_SCRIPT,
                "-TargetPath",
                norm,
                "-Mode",
                mode,
            ],
            capture_output=True,
            text=True,
            timeout=6,
            creationflags=flags,
            shell=False,
        )
        action = (res.stdout or "").strip()
        if action == "REUSED_SAME":
            return True, norm, f"已切回已打开的同目录窗口并选中目标{fallback_msg}"
        if action == "REUSED_NAVIGATED":
            return True, norm, f"已在现有文件管理器窗口中直接跳转并选中目标{fallback_msg}"
        return True, norm, f"已打开文件管理器并定位目标{fallback_msg}"
    except Exception:
        if os.path.isdir(norm):
            subprocess.Popen(["explorer.exe", norm], shell=False)
        else:
            subprocess.Popen(["explorer.exe", f"/select,{norm}"], shell=False)
        return True, norm, f"已打开文件管理器{fallback_msg}"
