import Cocoa

public final class StreamWindowManager {
    public static let shared = StreamWindowManager()
    private var windows: [CGDirectDisplayID: StreamWindowController] = [:]
    
    private init() {}
    
    public var hasWindows: Bool { !windows.isEmpty }
    public var windowCount: Int { windows.count }
    public var activeControllers: [StreamWindowController] { Array(windows.values) }
    
    public func openWindow(for displayID: CGDirectDisplayID, title: String, width: UInt = 1920, height: UInt = 1080, storageKey: String = "") {
        if let existing = windows[displayID] {
            existing.window?.makeKeyAndOrderFront(nil)
            return
        }
        let controller = StreamWindowController(
            displayID: displayID,
            title: title,
            width: width,
            height: height,
            index: windows.count,
            storageKey: storageKey
        )
        windows[displayID] = controller
    }
    
    public func closeWindow(for displayID: CGDirectDisplayID) {
        windows[displayID]?.closeStream()
        windows.removeValue(forKey: displayID)
    }
    
    public func window(for displayID: CGDirectDisplayID) -> NSWindow? {
        return windows[displayID]?.window
    }
    
    public func controller(for displayID: CGDirectDisplayID) -> StreamWindowController? {
        return windows[displayID]
    }

    public func controller(at index: Int) -> StreamWindowController? {
        let all = Array(windows.values)
        guard index >= 0 && index < all.count else { return nil }
        return all[index]
    }
    
    public func closeAllWindows() {
        for (_, controller) in windows {
            controller.closeStream()
        }
        windows.removeAll()
    }
    
    public func toggleFullScreen(for displayID: CGDirectDisplayID? = nil) {
        if let id = displayID, let controller = windows[id] {
            controller.toggleFullScreen()
        } else {
            windows.values.first?.toggleFullScreen()
        }
    }

    public func dismissAllHUDs() {
        for controller in windows.values {
            controller.dismissHUD()
        }
    }
}
