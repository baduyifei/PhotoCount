# PhotoCount v0.1.6

macOS 13+，Intel / Apple Silicon。仅统计 PhotoKit 可见照片与视频，不修改图库，不上传数据。

## 制作者：最后一次打包
在 Mac 终端运行 `cd ~/Downloads/PhotoCount-v0.1.6 && bash package.command`。
需要 Apple Command Line Tools（若缺少，运行 `xcode-select --install`）。脚本分别编译两种架构，合并、生成图标、本地签名、验证签名、制作并校验 DMG 和 APP ZIP，输出至 dist。不会退出、卸载或覆盖现有安装。可重复执行，覆盖 dist 中同版本产物。

## 接收者：安装
打开 DMG，将 PhotoCount 拖到 Applications。也可以解压 APP ZIP 后拖入应用程序。启动后通过菜单请求照片访问权限。若之前安装过旧版，先退出旧版；建议替换原安装位置，避免两个同标识符的副本及登录项冲突。原安装在 ~/Applications 的用户可直接拖到该目录替换。不要同时运行两个版本。登录项及照片授权可能需要重新确认。

## 签名限制
本地 ad-hoc 签名不是 Developer ID 签名，也没有 Apple 公证。接收者可能遇到 Gatekeeper 拦截；仅在确认来源和校验值可信后，按系统设置 > 隐私与安全性提供的“仍要打开”选项操作（若系统允许）。不关闭 Gatekeeper 或 SIP，不批量移除隔离属性。若系统不允许，需正式签名和公证版本。

## 验收
确认版本、两种架构、照片数量、显示切换、自动刷新及登录项。当前仅完成 Linux 环境下的源码差异与脚本静态检查；macOS 编译、DMG 生成和两种架构实机测试由实际打包验证。DMG 使用系统默认 Finder 布局，不包含定制背景。

## 重复打开验收
退出旧版并替换同一安装位置。启动后关闭引导，在 Finder 再次双击同一 APP，确认浮层重新出现。新版直接处理 Reopen Apple Event，并保留代理回调，延迟合并请求，使用 semitransient 浮层避免 Finder 激活切换立即关闭。首次启动标记保持不变。


v0.1.6: 每次进程启动均显示引导，包括登录自动启动；暂时不保证静默登录。
