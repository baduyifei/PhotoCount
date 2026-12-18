## v0.1.6 — 2026-12-18

- Replace status-item popover with retained floating NSPanel; anchor near menu bar, independent of menu tracking.
- Show on every process launch (including login temporarily), and on reopen. Remove premature first-run flag.
- Keep PhotoKit counting unchanged.

# v0.1.5 — 2026-12-18

- 直接处理 Reopen Apple Event，保留代理回调并合并重复请求。
- 延迟显示引导并调整浮层关闭行为，避免 Finder 激活切换干扰。
- 保留统计逻辑、首次启动标记及原图标；实机重复打开待验证。

# v0.1.4 — 2026-12-18

- 新增首次启动及再次打开时的菜单栏定位引导。
- 新增照片权限引导及菜单入口。
- 修复 lipo 参数顺序。
- 保留原统计逻辑及图标；DMG 分发。
- macOS 实机验证待完成。

# v0.1.3 — 2026-12-18

- 新增双架构编译及 Universal Binary 合并、签名校验、DMG 与 APP ZIP 打包、SHA-256 校验文件。
- 保留现有应用图标、应用标识符、统计逻辑、后台刷新及设置。
- 打包不修改现有安装；DMG 使用默认布局。
- 更新版本号；macOS 实机打包及跨架构运行待验证。

# v0.1.2 — 2026-12-18

- 修复显示模式和图标切换触发全图库扫描的问题。
- 后台串行统计，合并扫描期间的刷新请求；主线程仅更新界面。
- 保留原有 PhotoKit 筛选和计数规则、60 秒刷新及登录项设置。
- 更新时间表示最近完成的统计，而非显示设置变更。

# CHANGELOG

## v0.1.1 — 2026-12-18
- 原生 SF Symbols 菜单栏图标，默认显示。
- 三种显示模式，默认总项目数；使用 UserDefaults 保存设置。
- 统计数字使用可点击菜单项，点击复制数字。
- macOS 13+ SMAppService 登录启动开关，默认不主动注册。
- 标准 APP 图标、版本元数据、本地签名与安装脚本；备份已有安装。
- 保留 v0.1.0 的 PhotoKit 查询、隐藏及连拍过滤、分类计数和 60 秒刷新逻辑。
- 尚待 macOS 实机编译及登录项、权限、刷新验证。

## v0.1.0 — 2026-12-18
- 初始菜单栏统计工具；实机核对 150,288 张照片、53 个视频，合计 150,341。
