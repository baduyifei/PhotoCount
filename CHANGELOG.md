# PhotoCount — CHANGELOG

开发者与维护者：八度易飞·baduyifei（baduyifei@gmail.com）  

更新日期：2026-12-18（北京时间）  
当前实机验收基线：v0.1.6  
范围：v0.1.0–v0.1.6，共七个版本。按版本倒序维护；依据历史源码、原日志及用户实机反馈补录。未确认的测试不标记通过。

## [Unreleased]
### Documentation
- 补全 v0.1.0–v0.1.6 累计开发日志，统一开发者署名、README 与应用版权信息；本次为发布准备，不改变功能版本。

### Planned（未实现）
- 恢复登录自动启动时静默运行，保留手动启动及再次双击的定位反馈。
- 原创 APP Logo、高清图标资源、定制 DMG 安装窗口及视觉一致性。
- 补充 Apple Silicon 实机运行、登录启动、权限变化、长期运行及其他 Mac 分发测试。
- 当前仅 ad hoc 签名，尚无 Developer ID 签名和 Apple 公证；对外分发可能触发 Gatekeeper。

## [0.1.6] — 2026-12-18｜启动引导重构
### Changed / Fixed
- 将实际展示机制从 NSPopover 改为独立、持有引用的 NSPanel，避免依赖菜单栏按钮的浮层激活状态。
- 使用 SwiftUI NSHostingController、330×225 浮层、圆角系统材质、阴影、非激活面板及浮动窗口层级；根据菜单栏所在屏幕计算位置，提供屏幕回退定位。
- 使用 orderFrontRegardless 显示，避免 Finder 焦点切换导致窗口不可见；增加窗口位置日志。
- 移除过早写入的首次引导标记；每次进程启动均尝试显示引导。保留 Apple Event 与代理回调，延迟 0.35 秒并合并重复打开请求。
- 保留开始使用、稍后、授权及系统设置入口；已授权时设定 8 秒自动关闭，关闭时清理计时器和面板。
- 保留 PhotoKit 查询、异步计数、显示偏好、双架构 DMG/ZIP 打包及原图标。
### Validation
- 用户实机反馈 6/6：退出旧版并安装启动、独立浮层出现、定位正确、开始使用关闭、再次双击重新出现、统计及设置正常，全部通过。
- 8 秒自动关闭在本版未单独复验；此前 v0.1.4 浮层验收已被用户纠正，不作为有效证据。
### Known issues
- 为排查问题，登录自动启动也显示引导，尚未恢复静默；Apple Silicon 实机、长期稳定性和公证未验证。

## [0.1.5] — 2026-12-18｜重复启动修复尝试
### Added / Changed
- 通过 NSAppleEventManager 注册 kAEReopenApplication，保留 applicationShouldHandleReopen 代理回调；合并重复请求并延迟展示。
- 调整 NSPopover 关闭行为，尝试减少 Finder 激活切换影响；保留首次启动标记、授权引导和菜单入口。
- 保留统计、偏好、图标及 DMG 分发机制。
### Validation / Known issues
- 用户截图确认 DMG、ZIP、APP 和校验文件已生成，菜单栏出现图标。
- 用户确认首次启动与重复启动均未出现引导；本次修复未达到目标。后续由 v0.1.6 重构解决。

## [0.1.4] — 2026-12-18｜首次使用与启动反馈
### Added
- 新增 NSPopover 菜单栏定位引导，SwiftUI 欢迎内容、运行状态、开始使用按钮、权限引导及“使用引导”菜单入口。
- 设计首次启动及再次打开时展示、已授权时 8 秒关闭、登录启动尽量静默的交互。
### Fixed
- 将 lipo 架构验证命令改为文件路径在前、-verify_arch x86_64 arm64 在后，纳入正式打包脚本。
### Validation / Known issues
- 用户最初勾选部分引导测试通过，随后明确纠正：首次启动实际上也没有引导，重复启动同样失败。以纠正后的反馈为准，撤销相关通过记录。
- 首次展示标记写入过早；NSPopover 对菜单栏窗口及激活状态的依赖为怀疑因素，并非已单独证明的唯一根因。
- 保留原统计性能、原图标及 DMG 分发。

## [0.1.3] — 2026-12-18｜应用打包与分发
### Added
- package.command 自动编译 x86_64、arm64（最低 macOS 13），通过 lipo 合并 Universal Binary 并验证架构。
- 生成标准 APP bundle、ICNS 图标、ad hoc 签名并验证；生成 APP ZIP、含 Applications 链接的 UDZO DMG、SHA256SUMS.txt；校验 DMG 后打开 dist。
- 打包与安装分离，不主动覆盖运行中的旧版；普通接收者无需编译工具。
### Fixed / Incident
- 首次打包在 lipo -verify_arch 阶段失败：文件路径被识别为架构参数。用户按指导修正本地脚本后重新打包成功；正式源码修复纳入 v0.1.4。
### Validation / Known issues
- 用户终端截图确认签名验证通过、DMG 校验 VALID、打包完成；应用已拖入 Applications 并出现菜单栏图标。
- 尚未验证 Apple Silicon 实际运行及其他电脑 Gatekeeper 行为；DMG 为默认布局，原图标沿用，无公证。
- 启动无明显反馈，用户误认为应用未打开，触发 v0.1.4 需求。

## [0.1.2] — 2026-12-18｜性能优化
### Fixed / Changed
- 修复显示模式和图标切换调用 refresh() 导致主线程全图库扫描、鼠标转圈数秒的问题。
- 分离 render() 与 refresh()；显示偏好变化直接使用最近统计快照，不触发扫描。
- 使用 utility QoS 串行后台队列统计，主线程接收结果并更新菜单；合并扫描期间重复刷新请求。
- 更新时间改为最近完成统计的时间；保留手动刷新、60 秒定时及图库变化监听。
- 保留原筛选规则、分类计数、用户偏好、登录项和本地安装机制。
### Validation
- 用户确认点击后明显变快；后续 v0.1.6 验收确认统计及设置正常。未进行量化延迟基准测试，也未单独确认所有刷新压力场景。
### Known issues
- 仍需本地编译安装，用户提出可直接分发的 APP/DMG 需求。

## [0.1.1] — 2026-12-18｜显示与安装优化
### Added / Changed
- 原生 SF Symbols 照片图标（photo.on.rectangle），默认显示，可关闭。
- 三种模式：总项目数（默认）、照片 / 视频、总数（照片 + 视频）；UserDefaults 保存偏好。
- 统计菜单项可点击复制数字，改善禁用菜单项灰色文字的可读性。
- SMAppService.mainApp 登录启动开关，默认不主动注册，支持批准状态及系统设置入口。
- 标准 APP 图标、版本元数据、本地签名；build.command 编译后备份旧版并安装至 ~/Applications/PhotoCount.app。
- 保留 PhotoKit 筛选、计数和 60 秒刷新。
### Validation / Known issues
- 用户截图确认新版运行、版本号、三种模式入口、图标选项、登录项勾选及 150,341 总数（150,288 照片 + 53 视频）。登录后实际自动启动未单独验证。
- 切换显示模式或图标仍会同步遍历约 15 万资产，导致明显卡顿；由 v0.1.2 修复。

## [0.1.0] — 2026-12-18｜初始版本
### Added
- 背景：Mac Photos 分别显示照片和视频数量，iPhone 显示总数，用户希望免去手工加法并快速核对。
- 原生 Swift/AppKit 菜单栏工具，accessory 激活策略，无常驻 Dock 主窗口；字符图标及千分位总数。
- PhotoKit PHAsset.fetchAssets 分类统计 image/video，排除隐藏资产及不展开全部连拍资产；总数为两类相加。
- 采用 readWrite 授权级别以读取图库，程序没有写入或删除照片的调用；有限权限时提示统计可能不完整。
- 菜单展示总数、照片、视频、最近更新时间；提供立即刷新、打开照片、请求权限、系统设置和退出入口。
- 注册 PHPhotoLibraryChangeObserver，60 秒定时刷新；本地 Swift 编译、ad hoc 签名、macOS 13+，应用标识符 local.photocount.menu。
### Validation
- 用户在 Intel Mac 上成功编译、授权并运行；实机核对 150,288 照片 + 53 视频 = 150,341，与当时 Mac Photos 一致。
- 更早截图总数 150,368，与后续核对相差 27；不同时间的图库数量变化原因未确认，不视为已证明的统计错误。
### Known issues
- 主线程同步扫描、固定显示格式、灰色统计文字、无登录启动设置、需本地构建；后续逐步优化。

## 维护约定
- 每次版本迭代追加条目，保留历史；按 Added、Changed、Fixed、Validation、Known issues 等类别记录适用内容。
- 区分源码完成、静态检查、实机验证与计划；用户纠正验收时保留纠正记录。
- 版本号与应用、打包脚本、README 保持一致；仅补录文档不提升软件版本。
