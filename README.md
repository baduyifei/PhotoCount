# PhotoCount

轻量级 macOS 菜单栏照片与视频数量统计工具。

**开发者 / Developer：** 八度易飞·baduyifei（baduyifei@gmail.com）  
**当前版本 / Version：** v0.1.6  
**系统要求 / Requirements：** macOS 13.0+；Intel / Apple Silicon 通用构建。

## 功能 / Features

- 菜单栏显示照片、视频及总项目数，支持三种显示模式及图标开关。
- PhotoKit 后台异步统计、缓存渲染、图库变化监听及定时刷新。
- 登录启动设置、原生 NSPanel 启动定位引导。
- 不修改照片图库，不上传照片；有限授权可能导致统计不完整。

## 安装 / Installation

正式构建产物为 DMG。打开后将 PhotoCount 拖入 Applications，退出并替换旧版，避免同时运行不同位置的副本。首次启动按提示授权照片访问。

目前采用 ad hoc 签名，未完成 Developer ID 签名或 Apple 公证，其他 Mac 可能拦截启动。仅在确认来源可信后使用系统提供的允许打开选项，不关闭系统安全机制。

## 从源码构建 / Build

需要 macOS 和 Apple Command Line Tools。在仓库根目录运行：

```bash
bash package.command
```

脚本构建 x86_64 与 arm64 通用 APP，生成并验证 DMG、APP ZIP 和 SHA256SUMS.txt，输出至 `dist/`。不会自动替换现有安装。

## 版本历史 / Changelog

参见 [CHANGELOG.md](CHANGELOG.md)，包含 v0.1.0 至 v0.1.6 的开发、修复、失败尝试及实机验收记录。

## 验证与限制 / Validation

v0.1.6 已在开发者 Intel Mac 完成六项实机验收。Apple Silicon 实际运行、登录启动、8 秒自动关闭及长期稳定性仍待单独验证。当前登录自动启动也会显示引导；后续计划恢复静默启动。DMG 暂用默认布局及原有图标。

## 开发者 / Author

八度易飞·baduyifei（baduyifei@gmail.com）

## 许可证 / License

尚未选定开源许可证。公开源码不代表已授予开源使用、修改或再分发许可。

## License

[MIT](LICENSE). Historical source snapshots v0.1.0–v0.1.6 are also offered under MIT. See [history](HISTORY.md).
