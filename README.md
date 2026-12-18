# PhotoCount v0.1.0
macOS 13+ 菜单栏原型，使用 Swift、AppKit、PhotoKit。需要 Apple Command Line Tools（xcode-select --install）。解压后在终端进入目录，运行 `bash build.command`。首次点击菜单中的请求访问权限。PhotoKit 读取需要 readWrite 授权级别，但本程序没有任何写入图库的调用。每分钟及图库变化时刷新。统计排除隐藏项目和非代表性连拍，照片与视频相加；共享图库范围、与原生 UI 一致性必须在实际 Mac 上验证。没有联网、历史记录、同步状态检测或开机启动功能。源码在 Linux 环境仅做语法解析，未在 macOS 编译运行。构建后可将 app 移入应用程序目录。
