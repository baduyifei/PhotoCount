import AppKit
import Photos
import ServiceManagement

final class App: NSObject, NSApplicationDelegate, PHPhotoLibraryChangeObserver {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    let prefs = UserDefaults.standard
    var observing = false
    private let countQueue = DispatchQueue(label: "local.photocount.count", qos: .utility)
    private var counting = false
    private var pending = false
    private var snapshot: (photos: Int, videos: Int, date: Date)?
    private var access: PHAuthorizationStatus = .notDetermined
    var lastTitle = "—"
    var mode: Int { prefs.integer(forKey: "displayMode") }
    var showIcon: Bool { prefs.object(forKey: "showIcon") as? Bool ?? true }
    func updateButton(_ title: String) {
        lastTitle = title
        item.button?.title = title
        let image = showIcon ? NSImage(systemSymbolName: "photo.on.rectangle", accessibilityDescription: "照片") : nil
        image?.isTemplate = true
        item.button?.image = image
        item.button?.imagePosition = image == nil ? .noImage : .imageLeading
    }
    func preferencesMenu() {
        let parent = NSMenuItem(title: "显示设置", action: nil, keyEquivalent: "")
        let sub = NSMenu()
        for (i, title) in ["总项目数", "照片 / 视频", "总数（照片 + 视频）"].enumerated() {
            let entry = NSMenuItem(title: title, action: #selector(changeMode(_:)), keyEquivalent: "")
            entry.target = self; entry.tag = i; entry.state = mode == i ? .on : .off; sub.addItem(entry)
        }
        sub.addItem(.separator())
        let icon = NSMenuItem(title: "显示照片图标", action: #selector(toggleIcon), keyEquivalent: "")
        icon.target = self; icon.state = showIcon ? .on : .off; sub.addItem(icon)
        parent.submenu = sub; menu.addItem(parent)
        let login = NSMenuItem(title: "登录时自动启动", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        let status = SMAppService.mainApp.status
        login.state = status == .enabled ? .on : (status == .requiresApproval ? .mixed : .off)
        menu.addItem(login)
        if status == .requiresApproval { action("打开登录项设置以批准", #selector(openLoginSettings)) }
    }
    @objc func changeMode(_ sender: NSMenuItem) { prefs.set(sender.tag, forKey: "displayMode"); render() }
    @objc func toggleIcon() { prefs.set(!showIcon, forKey: "showIcon"); render() }
    @objc func openLoginSettings() { SMAppService.openSystemSettingsLoginItems() }
    @objc func toggleLogin() {
        do {
            let service = SMAppService.mainApp
            if service.status == .enabled { try service.unregister() }
            else if service.status == .requiresApproval { openLoginSettings() }
            else { try service.register() }
        } catch {
            let alert = NSAlert(); alert.messageText = "无法修改登录项"; alert.informativeText = error.localizedDescription; alert.runModal()
        }
        render()
    }
    @objc func copyLine(_ sender: NSMenuItem) {
        NSPasteboard.general.clearContents(); NSPasteboard.general.setString(sender.representedObject as? String ?? sender.title, forType: .string)
    }
    func countLine(_ title: String, _ value: String) {
        let entry = NSMenuItem(title: title + value, action: #selector(copyLine(_:)), keyEquivalent: "")
        entry.target = self; entry.representedObject = value; entry.toolTip = "点击复制数量"; menu.addItem(entry)
    }
    var timer: Timer?
    func applicationDidFinishLaunching(_ notification: Notification) {
        item.menu = menu
        updateButton("…")
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in self?.refresh() }
    }
    func line(_ title: String) { let entry = NSMenuItem(title: title, action: nil, keyEquivalent: ""); entry.isEnabled = false; menu.addItem(entry) }
    func action(_ title: String, _ selector: Selector) { let entry = NSMenuItem(title: title, action: selector, keyEquivalent: ""); entry.target = self; menu.addItem(entry) }
    @objc func refresh() {
        access = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        guard access == .authorized || access == .limited else {
            snapshot = nil; pending = false; render(); return
        }
        if !observing { PHPhotoLibrary.shared().register(self); observing = true }
        if counting { pending = true; return }
        counting = true
        if snapshot == nil { render() }
        countQueue.async { [weak self] in
            let options = PHFetchOptions(); options.includeHiddenAssets = false; options.includeAllBurstAssets = false
            let assets = PHAsset.fetchAssets(with: options)
            var photos = 0; var videos = 0
            assets.enumerateObjects { asset, _, _ in
                if asset.mediaType == .image { photos += 1 }
                if asset.mediaType == .video { videos += 1 }
            }
            let result = (photos: photos, videos: videos, date: Date())
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.counting = false
                let current = PHPhotoLibrary.authorizationStatus(for: .readWrite)
                if current == self.access && (current == .authorized || current == .limited) {
                    self.snapshot = result
                } else { self.snapshot = nil }
                self.access = current
                self.render()
                if self.pending { self.pending = false; self.refresh() }
            }
        }
    }
    func render() {
        guard access == .authorized || access == .limited else {
            menu.removeAllItems(); updateButton("—")
            line("需要照片访问权限")
            action("请求访问权限", #selector(requestAccess))
            action("打开系统设置", #selector(settings))
            preferencesMenu(); action("退出 PhotoCount", #selector(quit)); return
        }
        guard let data = snapshot else {
            menu.removeAllItems(); updateButton("…")
            line("正在统计图库…")
            preferencesMenu(); action("退出 PhotoCount", #selector(quit)); return
        }
        let photos = data.photos; let videos = data.videos
        let total = photos + videos
        let f = NumberFormatter(); f.numberStyle = .decimal
        func fmt(_ n: Int) -> String { f.string(from: NSNumber(value: n)) ?? String(n) }
        switch mode {
        case 1: updateButton(fmt(photos) + " / " + fmt(videos))
        case 2: updateButton(fmt(total) + " (" + fmt(photos) + " + " + fmt(videos) + ")")
        default: updateButton(fmt(total))
        }
        menu.removeAllItems()
        line("PhotoCount · 照片图库统计")
        countLine("全部项目：", fmt(total)); countLine("照片：", fmt(photos)); countLine("视频：", fmt(videos))
        if access == .limited { line("有限权限：统计可能不完整") }
        line("PhotoKit 可见资产 · 不含隐藏项目")
        line("更新：" + DateFormatter.localizedString(from: data.date, dateStyle: .none, timeStyle: .medium))
        menu.addItem(.separator()); action("立即刷新", #selector(refresh)); action("打开照片", #selector(openPhotos)); preferencesMenu(); menu.addItem(.separator()); line("版本 v0.1.3"); action("退出 PhotoCount", #selector(quit))
    }
    @objc func requestAccess() { PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] _ in DispatchQueue.main.async { self?.refresh() } } }
    @objc func settings() { if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Photos") { NSWorkspace.shared.open(url) } }
    @objc func openPhotos() { if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Photos") { NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil) } }
    @objc func quit() { NSApp.terminate(nil) }
    func photoLibraryDidChange(_ changeInstance: PHChange) { DispatchQueue.main.async { [weak self] in self?.refresh() } }
}
let app = NSApplication.shared
let delegate = App(); app.delegate = delegate; app.setActivationPolicy(.accessory); app.run()
