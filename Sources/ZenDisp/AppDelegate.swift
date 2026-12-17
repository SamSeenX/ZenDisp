import Cocoa
import Carbon

public final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let statusMenu = NSMenu()
    private var eventMonitor: Any?
    private var localMonitor: Any?
    
    public func applicationDidFinishLaunching(_ notification: Notification) {
        ThemeManager.shared.applyTheme()
        setupStatusItem()
        setupPanicHotkey()
        GlobalHotkeyManager.shared.start()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            PermissionPromptController.shared.showPromptIfNeeded()
        }
    }

    public func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        SettingsWindowController.shared.showWindow()
        return true
    }

    public func applicationDidBecomeActive(_ notification: Notification) {
        if PermissionPromptController.shared.isPermissionGranted {
            StreamWindowManager.shared.setAlwaysOnTop(true)
        }
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = "ZenDisp"
            button.image = NSImage(systemSymbolName: "display.2", accessibilityDescription: "ZenDisp")
            button.imagePosition = .imageLeading
            MenuPopoverController.shared.registerButton(button)
        }
    }
    
    private func setupPanicHotkey() {
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
            self.handleKeyEvent(event)
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if self.handleKeyEvent(event) {
                return nil
            }
            return event
        }
    }

    @discardableResult
    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let key = event.keyCode

        // Panic Reset: Option + Command + Control + R (keyCode 15)
        if flags == [.option, .command, .control] && key == 15 {
            DispatchQueue.main.async { MenuBarController.shared.panicReset() }
            return true
        }
        // Release Cursor: Control + Escape (keyCode 53)
        if flags.contains(.control) && key == 53 {
            DispatchQueue.main.async { CursorRouter.shared.releaseToHost() }
            return true
        }
        // Dismiss HUD: Option + D (keyCode 2)
        if flags == .option && key == 2 {
            DispatchQueue.main.async { StreamWindowManager.shared.dismissAllHUDs() }
            return true
        }
        // Exit Full Screen: Escape (keyCode 53) when full screen
        if flags.isEmpty && key == 53 {
            if let fsController = StreamWindowManager.shared.activeControllers.first(where: { $0.window?.styleMask.contains(.fullScreen) == true }) {
                DispatchQueue.main.async { fsController.toggleFullScreen() }
                return true
            }
        }
        // Warp Cursor: Control + Option + W (keyCode 13)
        if flags == [.control, .option] && key == 13 {
            let activeIDs = VirtualDisplayManager.shared.activeDisplayIDs
            if let firstID = activeIDs.first {
                DispatchQueue.main.async { CursorRouter.shared.warpToCenter(of: firstID) }
                return true
            }
        }
        // Warp Cursor by Index: Control + Option + 1..9 (keyCodes 18, 19, 20, 21, 23, 22, 26, 28, 25)
        let numberKeyCodes: [UInt16: Int] = [18: 0, 19: 1, 20: 2, 21: 3, 23: 4, 22: 5, 26: 6, 28: 7, 25: 8]
        if flags == [.control, .option], let index = numberKeyCodes[key] {
            let activeIDs = VirtualDisplayManager.shared.activeDisplayIDs
            if index < activeIDs.count {
                let targetID = activeIDs[index]
                DispatchQueue.main.async { CursorRouter.shared.warpToCenter(of: targetID) }
                return true
            }
        }
        let isCtrlOpt = flags.contains(.control) && flags.contains(.option) && !flags.contains(.command)
        // Split Tile Vertical: Control + Option + V (default keyCode 9)
        if isCtrlOpt && key == TileKeybindSettings.splitVerticalKeyCode {
            DispatchQueue.main.async { _ = StreamWindowManager.shared.splitActiveTiledScreen(orientation: .vertical) }
            return true
        }
        // Split Tile Horizontal: Control + Option + H (default keyCode 4)
        if isCtrlOpt && key == TileKeybindSettings.splitHorizontalKeyCode {
            DispatchQueue.main.async { _ = StreamWindowManager.shared.splitActiveTiledScreen(orientation: .horizontal) }
            return true
        }
        // Close Active Tile: Control + Option + Delete/Backspace (keyCode 51)
        if isCtrlOpt && (key == 51 || key == TileKeybindSettings.closeTileKeyCode) {
            DispatchQueue.main.async { StreamWindowManager.shared.closeActiveTile() }
            return true
        }
        return false
    }
    
    public func applicationWillTerminate(_ notification: Notification) {
        MenuBarController.shared.panicReset()
    }
}
