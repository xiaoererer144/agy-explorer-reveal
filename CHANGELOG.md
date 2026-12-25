# Changelog

## v1.0.0 (2026-12-25)

- **首次发布**：将 Windows 原生 `agyreveal://` 文件管理器一键直达能力完整封装为 Antigravity 标准插件。
- **零网页弹窗 & 零常驻进程**：通过 HKCU 自定义 URL 协议按需静默执行 `protocol_handler.pyw`，点击不弹出内置浏览器标签页，平时 0 MB 内存占用。
- **三种窗口复用模式**：基于 Windows `Shell.Application` COM 接口实现 `reuse_any`（单窗口复用）、`reuse_same`（同目录复用）与 `new_window`（每次新开）三档切换，并附带原生暗色图形设置窗口 `settings_ui.pyw`。
- **开箱即用安装器**：提供仓库根目录 `setup.ps1` 与插件内 `scripts/install.ps1` / `scripts/uninstall.ps1`，自动生成本机随机 CSRF Token 并同步至规则文件。
