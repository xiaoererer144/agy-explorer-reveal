# Explorer Reveal · 文件管理器一键直达（Antigravity 插件）

<p align="center">
  <img src="assets/logo.svg" width="96" height="96" alt="Explorer Reveal Logo" />
</p>

<p align="center">
  <strong>告别手动复制路径与多余浏览器标签页 —— 在 Google Antigravity 聊天中点击链接，零弹窗直达 Windows 文件管理器并高亮选中目标文件。</strong>
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011-0078D6?style=flat-square&logo=windows" />
  <img alt="Antigravity Plugin" src="https://img.shields.io/badge/Antigravity-Plugin%20v1.0.0-00f0ff?style=flat-square" />
  <img alt="Zero Daemon" src="https://img.shields.io/badge/Background%20Process-0%20MB%20Idle-00ff88?style=flat-square" />
  <img alt="License" src="https://img.shields.io/badge/License-MIT-ffd700?style=flat-square" />
</p>

---

## 为什么需要这个插件？

在使用 Antigravity 生成**高清大图（4K/8K PNG）、视频、压缩包、成品文档或新项目目录**时，默认点击 `file:///` 链接往往会遇到两个痛点：

1. **内置预览打不开大文件/视频**：点链接会提示无法在内置浏览器打开，只能手动复制一长串路径粘贴到资源管理器。
2. **HTTP 本地桥接会多弹网页标签 + 堆满文件夹窗口**：传统本地 Web 服务每次点击都会在 Antigravity 内置浏览器残留一个空白/提示标签页，而且多次调用 `explorer.exe /select` 会在桌面堆出七八个文件管理器窗口。

**Explorer Reveal** 通过 **Windows 用户级原生 URL 协议（`agyreveal://`）+ Windows Shell COM 窗口复用接口** 彻底解决了这两个问题：

- ⚡ **零网页弹窗**：点击聊天里的 `[📂 定位目录]` 直接唤起系统资源管理器，**绝不打开任何浏览器标签页**。
- 🪶 **零后台驻留**：无需常驻服务、无需监听端口、无需开机自启项；仅在点击瞬间由 `pythonw.exe` 无黑框瞬时执行并在 0.3 秒内退出，平时 **0 MB 内存占用**。
- 🪟 **智能窗口复用**：内置三种窗口管理模式（默认「单窗口复用」），避免桌面被一堆重复文件夹窗口塞满，并提供原生暗色图形化设置弹窗随时切换。
- 🔒 **安全防跨站滥用**：安装时在本地自动生成 32 位随机 Token，拒绝未授权外部页面触发，且仅对**已存在的绝对路径**执行无 Shell 注入的定位操作。
- 🧩 **完整 Antigravity 插件形态**：内置 `rules/AGENTS.md`（启用即自动在交付文件旁附带直达链接）与 `skills/explorer-reveal/SKILL.md`（支持自然语言修改设置、修复或卸载）。

---

## 工作原理

```mermaid
flowchart LR
    A["Antigravity 聊天点击<br/>agyreveal://reveal?token=...&path=..."] --> B["Windows 注册表 HKCU<br/>URL 协议分发 (无需管理员)"]
    B --> C["pythonw.exe 静默执行<br/>protocol_handler.pyw"]
    C --> D{"校验本机随机 Token<br/>& 绝对路径存在性"}
    D -- "校验失败" --> E["静默丢弃"]
    D -- "通过" --> F["explorer_ctl.py 读取<br/>config.json 窗口模式"]
    F --> G["Shell.Application COM<br/>复用窗口 / 跳转 / 高亮选中目标"]
```

---

## 三种文件管理器窗口模式

你可以随时点击聊天中的 **`[⚙️ 窗口设置]`** 链接，或直接双击 `scripts\settings_ui.pyw` 弹出原生图形化设置窗口切换模式（即时生效，无需重启）：

| 模式键值 | 名称 | 行为说明 | 推荐场景 |
| :--- | :--- | :--- | :--- |
| `reuse_any` | **单窗口复用（默认）** | 若桌面已有打开的文件管理器窗口，直接将其原位跳转到目标目录、置顶并高亮选中文件；仅在无已开窗口时新建。 | 桌面洁癖、高频查看 AI 产出文件 |
| `reuse_same` | **同目录复用** | 若目标目录已在某个窗口打开，直接切回该窗口并选中文件；若为新目录则新开窗口。 | 需要同时对比多个不同项目目录 |
| `new_window` | **每次新开窗口** | 每次点击都通过 `explorer.exe /select` 打开一个全新的独立文件管理器窗口。 | 习惯为每次任务保留独立窗口 |

---

## 环境要求

- **操作系统**：Windows 10 / Windows 11
- **运行环境**：Python 3.8+（需包含标准库 `tkinter` 及 `pythonw.exe`，Windows 官方 Python 安装包默认自带，**无需安装任何第三方 pip 依赖**）
- **客户端**：Google Antigravity 桌面端（无需管理员权限）

---

## 快速安装

### 方式一：一键脚本安装（推荐）

1. 克隆或下载本仓库到本地任意位置：
   ```powershell
   git clone https://github.com/xiaoererer144/agy-explorer-reveal.git
   cd agy-explorer-reveal
   ```
2. 运行根目录的一键安装脚本（自动复制到 `%USERPROFILE%\.gemini\config\plugins\explorer-reveal`、生成本机随机 Token、同步规则并注册 `agyreveal://` 协议）：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
   ```
3. 完成！打开 Antigravity 即可生效（如插件管理页侧栏尚未刷新出图标，重启一次 Antigravity 即可）。

### 方式二：直接克隆到 Antigravity 插件目录

```powershell
git clone https://github.com/xiaoererer144/agy-explorer-reveal.git "$env:USERPROFILE\.gemini\config\plugins\explorer-reveal"
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\plugins\explorer-reveal\scripts\install.ps1"
```

---

## 使用方式

插件启用后，无需手动敲任何命令：

1. **自动附带直达链接**：每当 Antigravity 生成图片、视频、压缩包、文档或新建项目目录时，会在常规文件链接旁自动附上：
   - **`[📂 定位目录]`**：点击后直接弹出/切回 Windows 资源管理器并高亮选中该文件（若目标是目录则直接进入该目录）。
   - **`[⚙️ 窗口设置]`**：点击后弹出原生暗色设置窗口，随时切换窗口复用策略。
2. **自然语言管理**（内置 `explorer-reveal` 技能）：
   - 对 Antigravity 说：*“打开文件管理器窗口复用模式设置面板”*
   - 对 Antigravity 说：*“把文件管理器打开方式切换为同目录复用”*
   - 对 Antigravity 说：*“检查并修复 agyreveal 原生协议注册状态”*

---

## 目录结构

```text
agy-explorer-reveal/
├── plugin.json                    # Antigravity 插件清单（名称、图标、推荐提示词）
├── setup.ps1                      # 仓库根目录一键部署 + 安装脚本
├── README.md                      # 完整使用说明文档
├── CHANGELOG.md                   # 版本更新记录
├── LICENSE                        # MIT 开源协议
├── .gitignore                     # 忽略本机 token.txt 与 config.json
├── assets/
│   └── logo.svg                   # 高对比度矢量插件图标（适配深浅主题）
├── rules/
│   └── AGENTS.md                  # 启用插件时自动加载的直达链接输出规则
├── skills/
│   └── explorer-reveal/
│       └── SKILL.md               # 插件管理、排障与窗口模式切换技能
└── scripts/
    ├── install.ps1                # 注册 HKCU agyreveal:// 协议 & 自动生成随机 Token
    ├── uninstall.ps1              # 干净移除 HKCU 协议注册表项
    ├── protocol_handler.pyw       # 原生协议无黑框入口（Token 校验 + 路由分发）
    ├── explorer_ctl.py            # 配置读写与路径安全校验核心模块
    ├── reveal_explorer.ps1        # Windows Shell COM 窗口复用 / 跳转 / SelectItem 高亮
    └── settings_ui.pyw            # 零网页原生暗色 Tkinter 设置弹窗
```

---

## 安全设计说明

| 风险点 | 防护措施 |
| :--- | :--- |
| 外部恶意网页调用 `agyreveal://` | 每次本机安装独立生成 32 位密码学随机 Token（存于本地忽略的 `scripts/token.txt`），使用 `hmac.compare_digest` 恒定时间校验，无匹配 Token 直接静默丢弃。 |
| 命令注入（Shell Injection） | 全程使用参数列表调用进程（`shell=False`），严格校验绝对路径并通过 `os.path.exists` 验证目标真实存在，绝不执行任意命令。 |
| 隐私与权限最小化 | 仅写入当前用户注册表 `HKCU:\Software\Classes\agyreveal`，**无需 UAC 管理员权限**，不联网、不监听端口、不上传任何数据。 |

---

## 常见问题（FAQ）

<details>
<summary><strong>Q1：点击 <code>[📂 定位目录]</code> 后没有反应？</strong></summary>

1. 确认系统 PATH 中可以找到 `python.exe` 且同目录下存在 `pythonw.exe`。
2. 重新运行 `scripts\install.ps1` 修复注册表路径与 Token 同步。
3. 确认目标路径未被删除（若文件已删除但父目录仍在，插件会自动打开其父目录）。
</details>

<details>
<summary><strong>Q2：为什么单窗口复用模式偶尔还是新开了窗口？</strong></summary>

当桌面上当前**没有任何已打开的文件管理器窗口**，或者已有窗口是“主文件夹 / 此电脑”等虚拟系统页无法通过标准文件系统路径导航时，脚本会自动平滑降级为打开新窗口并精准选中文件。
</details>

<details>
<summary><strong>Q3：如何彻底卸载？</strong></summary>

1. 运行卸载脚本清理注册表协议：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\plugins\explorer-reveal\scripts\uninstall.ps1"
   ```
2. 在 Antigravity 插件管理页卸载，或直接删除 `%USERPROFILE%\.gemini\config\plugins\explorer-reveal` 目录即可，系统零残留。
</details>

---

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。
