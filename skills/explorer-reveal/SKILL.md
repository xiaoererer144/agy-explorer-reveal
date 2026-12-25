---
name: explorer-reveal
description: Manage, install, configure, or troubleshoot the Windows native agyreveal:// one-click File Explorer reveal protocol and its window reuse modes (reuse_any, reuse_same, new_window). Activate when the user asks to change Explorer window reuse settings, open the settings popup, reinstall/repair agyreveal://, or uninstall the protocol.
---

# Explorer Reveal Plugin Skill

This plugin provides zero-browser-tab, zero-background-process one-click File Explorer reveal links on Windows via the `agyreveal://` HKCU URL protocol.

## Paths

- Plugin root: `%USERPROFILE%\.gemini\config\plugins\explorer-reveal`
- Scripts directory: `%USERPROFILE%\.gemini\config\plugins\explorer-reveal\scripts`
- Runtime state (auto-generated locally inside `scripts/`, git-ignored):
  - `token.txt`: 32-char hex CSRF token validated by `protocol_handler.pyw`
  - `config.json`: `{"window_mode": "reuse_any" | "reuse_same" | "new_window"}`

## Window Modes

- `reuse_any` (**单窗口复用**, default): If any File Explorer window is already open, reuses it by navigating to the target folder and selecting the file (prevents window clutter). Opens a new window only if none are open.
- `reuse_same` (**同目录复用**): Reuses an open Explorer window only when it already displays the exact target folder; opens a new window for different folders.
- `new_window` (**每次新开窗口**): Always opens a brand-new Explorer window (`explorer.exe /select,<path>`).

## Common Operations

### 1. Install or Repair Protocol Registration
Run the bundled PowerShell installer (HKCU only, no admin required):
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\plugins\explorer-reveal\scripts\install.ps1"
```
This ensures `token.txt` and `config.json` exist, registers `HKCU:\Software\Classes\agyreveal`, and injects the local random token into `rules/AGENTS.md`.

### 2. Change Window Mode
Read the local token from `$env:USERPROFILE\.gemini\config\plugins\explorer-reveal\scripts\token.txt` and either:
- Give the user `[⚙️ 打开窗口复用设置](agyreveal://settings?token=<TOKEN>)` to pop up the native Tkinter settings window (`settings_ui.pyw`), OR
- Update `scripts\config.json` directly with `{"window_mode": "<mode>"}`.

### 3. Uninstall Protocol Cleanly
If the user wants to remove the Windows registry protocol completely:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\plugins\explorer-reveal\scripts\uninstall.ps1"
```
