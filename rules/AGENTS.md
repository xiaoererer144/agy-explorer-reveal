# 文件管理器一键直达规则（Windows · `explorer-reveal` 插件）

本机已启用 **Explorer Reveal** 插件并注册了 Windows 原生 URL 协议 `agyreveal://`（无后台进程、点击不弹出任何网页标签）。

## 输出文件链接规范

当你向用户交付或提及本机**图片、视频、压缩包、成品文档、生成资产或新建项目目录**时，除常规 `[文件名](file:///...)` 外，顺手在旁边附带一个零网页直达链接，方便用户一键打开 Windows 文件管理器并高亮选中该文件：

- **定位文件/目录**：`[📂 定位目录](agyreveal://reveal?token=<YOUR_TOKEN>&path=<URL编码后的绝对路径>)`
- **打开窗口复用设置**：`[⚙️ 窗口设置](agyreveal://settings?token=<YOUR_TOKEN>)`

## 路径编码注意事项
- 必须使用绝对路径，并对路径做标准 URL 编码（例如 `C:/Users/Alice/a b.png` → `C%3A%2FUsers%2FAlice%2Fa%20b.png`）。
- 仅在用户本机交付或明确需要打开目录的文件旁附带即可，不必对每个代码行引用都重复添加，保持回复简洁清爽。
- 若上方 `<YOUR_TOKEN>` 尚未被安装脚本替换，请先引导或运行 `%USERPROFILE%\.gemini\config\plugins\explorer-reveal\scripts\install.ps1` 自动生成本机随机 Token 并注册协议。
- 若用户需要调整“单窗口复用 / 同目录复用 / 每次新开”模式、重装或卸载协议，激活本插件的 `explorer-reveal` 技能处理。
