import Cocoa

public final class PermissionPromptController: NSObject {
    public static let shared = PermissionPromptController()
    private var promptWindow: NSWindow?

    public var isPermissionGranted: Bool {
        CGPreflightScreenCaptureAccess()
    }

    public func openSecuritySettings() {
        StreamWindowManager.shared.setAlwaysOnTop(false)
        promptWindow?.level = .normal
        _ = CGRequestScreenCaptureAccess()
        let urls = [
            "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_ScreenCapture",
            "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
        ]
        for raw in urls {
            if let url = URL(string: raw), NSWorkspace.shared.open(url) {
                return
            }
        }
    }

    public func showPromptIfNeeded(force: Bool = false) {
        if isPermissionGranted && !force { return }
        if promptWindow != nil {
            promptWindow?.level = NSWindow.Level(Int(CGWindowLevelForKey(.floatingWindow)) + 1)
            promptWindow?.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let w: CGFloat = 460
        let h: CGFloat = 340
        let rect = NSRect(x: 0, y: 0, width: w, height: h)
        let win = NSWindow(contentRect: rect, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        win.title = "ZenDisp Setup"
        win.center()
        win.isReleasedWhenClosed = false
        win.level = NSWindow.Level(Int(CGWindowLevelForKey(.floatingWindow)) + 1)

        let visualEffect = NSVisualEffectView(frame: rect)
        visualEffect.material = .windowBackground
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        win.contentView = visualEffect

        let iconView = NSImageView(frame: NSRect(x: 20, y: h - 70, width: 48, height: 48))
        iconView.image = NSImage(systemSymbolName: "lock.shield", accessibilityDescription: nil)
        iconView.contentTintColor = ThemeManager.warningAmber
        visualEffect.addSubview(iconView)

        let titleLabel = NSTextField(labelWithString: "Screen Recording Access Required")
        titleLabel.font = NSFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = ThemeManager.labelColor
        titleLabel.frame = NSRect(x: 80, y: h - 55, width: 360, height: 24)
        visualEffect.addSubview(titleLabel)

        let descText = """
ZenDisp streams virtual displays directly into floating Picture-in-Picture windows using Apple ScreenCaptureKit.

macOS requires Screen Recording permission to stream frames:

1. Click 'Open System Settings' below
2. Turn the toggle ON next to ZenDisp
3. Click 'Quit & Reopen' when macOS asks to apply permissions
"""
        let bodyLabel = NSTextField(wrappingLabelWithString: descText)
        bodyLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
        bodyLabel.textColor = ThemeManager.secondaryLabelColor
        bodyLabel.frame = NSRect(x: 24, y: 80, width: 412, height: 180)
        visualEffect.addSubview(bodyLabel)

        let openBtn = NSButton(title: "Open System Settings", target: self, action: #selector(handleOpenSettings))
        openBtn.bezelStyle = .rounded
        openBtn.keyEquivalent = "\r"
        openBtn.frame = NSRect(x: w - 195, y: 20, width: 175, height: 32)
        visualEffect.addSubview(openBtn)

        let relaunchBtn = NSButton(title: "Quit & Reopen", target: self, action: #selector(handleRelaunch))
        relaunchBtn.bezelStyle = .rounded
        relaunchBtn.frame = NSRect(x: w - 330, y: 20, width: 125, height: 32)
        visualEffect.addSubview(relaunchBtn)

        let laterBtn = NSButton(title: "Later", target: self, action: #selector(handleDismiss))
        laterBtn.bezelStyle = .rounded
        laterBtn.frame = NSRect(x: 20, y: 20, width: 80, height: 32)
        visualEffect.addSubview(laterBtn)

        promptWindow = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func handleOpenSettings() {
        openSecuritySettings()
    }

    @objc private func handleRelaunch() {
        promptWindow?.close()
        promptWindow = nil
        let bundleURL = Bundle.main.bundleURL
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-n", bundleURL.path]
        try? task.run()
        NSApp.terminate(nil)
    }

    @objc private func handleDismiss() {
        promptWindow?.close()
        promptWindow = nil
    }
}
