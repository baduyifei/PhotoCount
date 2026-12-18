import AppKit
import Photos

final class App: NSObject, NSApplicationDelegate, PHPhotoLibraryChangeObserver {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var observing = false
    var timer: Timer?
    func applicationDidFinishLaunching(_ notification: Notification) {
        item.menu = menu
        item.button?.title = "照片 …"
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.refresh() }
    }
    func line(_ title: String) { let entry = NSMenuItem(title: title, action: nil, keyEquivalent: ""); entry.isEnabled = false; menu.addItem(entry) }
    func action(_ title: String, _ selector: Selector) { let entry = NSMenuItem(title: title, action: selector, keyEquivalent: ""); entry.target = self; menu.addItem(entry) }
    @objc func refresh() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        guard status == .authorized || status == .limited else {
            menu.removeAllItems(); item.button?.title = "照片 —"
            line("需要照片访问权限")
            action("请求访问权限", #selector(requestAccess))
            action("打开系统设置", #selector(settings))
            action("退出 PhotoCount", #selector(quit)); return
        }
        if !observing { PHPhotoLibrary.shared().register(self); observing = true }
        let options = PHFetchOptions(); options.includeHiddenAssets = false; options.includeAllBurstAssets = false
        let assets = PHAsset.fetchAssets(with: options)
        var photos = 0; var videos = 0
        assets.enumerateObjects { asset, _, _ in
            if asset.mediaType == .image { photos += 1 }
            if asset.mediaType == .video { videos += 1 }
        }
        let total = photos + videos
        let f = NumberFormatter(); f.numberStyle = .decimal
        func fmt(_ n: Int) -> String { f.string(from: NSNumber(value: n)) ?? String(n) }
        item.button?.title = "▧ " + fmt(total)
        menu.removeAllItems()
        line("PhotoCount · 照片图库统计")
        line("全部项目：" + fmt(total)); line("照片：" + fmt(photos)); line("视频：" + fmt(videos))
        if status == .limited { line("有限权限：统计可能不完整") }
        line("PhotoKit 可见资产 · 不含隐藏项目")
        line("更新：" + DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium))
        menu.addItem(.separator()); action("立即刷新", #selector(refresh)); action("打开照片", #selector(openPhotos)); action("退出 PhotoCount", #selector(quit))
    }
    @objc func requestAccess() { PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] _ in DispatchQueue.main.async { self?.refresh() } } }
    @objc func settings() { if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos") { NSWorkspace.shared.open(url) } }
    @objc func openPhotos() { if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Photos") { NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil) } }
    @objc func quit() { NSApp.terminate(nil) }
    func photoLibraryDidChange(_ changeInstance: PHChange) { DispatchQueue.main.async { [weak self] in self?.refresh() } }
}
let app = NSApplication.shared
let delegate = App(); app.delegate = delegate; app.setActivationPolicy(.accessory); app.run()
