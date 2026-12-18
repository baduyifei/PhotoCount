# PhotoCount — CHANGELOG

历史补录日期：2026-12-18；截至 v0.1.3 的累计版本记录（包含后续确认的历史验收结果）。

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
