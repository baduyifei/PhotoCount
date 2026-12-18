# PhotoCount v0.1.2
macOS 13+，Intel / Apple Silicon 本机编译。需要 Apple Command Line Tools（`xcode-select --install`）。

解压后进入 PhotoCount 文件夹，执行 `bash build.command`。构建成功后自动停止旧 PhotoCount 进程，将新版安装至 `~/Applications/PhotoCount.app` 并启动。已有该位置的旧版本会备份；原下载目录中的旧版不会删除。不要同时启动旧版。若权限重新弹出，请授权照片访问。

菜单栏点击数字打开菜单；点击统计数字可复制；显示设置可切换三种模式和图标。登录时自动启动默认不主动注册，手动点击开关；如需批准，在系统设置的登录项中确认。退出不会取消登录项。

统计查询与 v0.1.0 相同：PhotoKit 可见资产，排除隐藏项目和全部连拍展开；只统计 image/video。系统授权为 readWrite，但程序不调用图库写入接口。无网络上传。

本地 ad-hoc 签名，不是 Apple Developer ID 签名或公证发行版。当前仅完成源码与静态检查，实际编译、登录项、授权和统计需在 Mac 验证。回退：退出新版，打开原下载目录旧版 APP；如启用了新版登录项，请先关闭。

显示设置使用最近一次统计缓存；图库扫描在后台执行。首次统计完成前显示省略号。
