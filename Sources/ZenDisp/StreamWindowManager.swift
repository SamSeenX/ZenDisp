import Cocoa

public final class StreamWindowManager {
    public static let shared = StreamWindowManager()
    private var windows: [CGDirectDisplayID: StreamWindowController] = [:]
    public private(set) var tiledController: TiledWindowController?
    
    private init() {}
    
    public var hasWindows: Bool { !windows.isEmpty || tiledController != nil }
    public var windowCount: Int { windows.count + (tiledController != nil ? 1 : 0) }
    public var activeControllers: [StreamWindowController] { Array(windows.values) }

    public func openTiledStudio(for displayID: CGDirectDisplayID, preset: DisplayPreset) {
        if let existing = tiledController {
            existing.window?.makeKeyAndOrderFront(nil)
            return
        }
        tiledController = TiledWindowController(initialDisplayID: displayID, preset: preset)
    }

    public func setTiledController(_ tc: TiledWindowController?) {
        tiledController = tc
    }

    public func isDisplayTiled(_ id: CGDirectDisplayID) -> Bool {
        return tiledController?.rootNode.allLeafDisplays().contains(id) ?? false
    }

    public func splitActiveTiledScreen(orientation: TileSplitOrientation) -> Bool {
        if let tc = tiledController, tc.window?.isVisible == true {
            return tc.splitTile(orientation: orientation)
        }
        // If a standard window is open, convert it into Tiled Studio on the fly
        if let (dID, swc) = windows.first, let preset = VirtualDisplayManager.shared.preset(for: dID) {
            let savedFrame = swc.window?.frame ?? .zero
            swc.closeStream()
            windows.removeValue(forKey: dID)
            let tc = TiledWindowController(initialDisplayID: dID, preset: preset)
            tc.window?.setFrame(savedFrame, display: true)
            tiledController = tc
            return tc.splitTile(orientation: orientation)
        }
        // If an active virtual display exists without an open window:
        if let dID = VirtualDisplayManager.shared.activeDisplayIDs.first,
           let preset = VirtualDisplayManager.shared.preset(for: dID) {
            let tc = TiledWindowController(initialDisplayID: dID, preset: preset)
            tiledController = tc
            return tc.splitTile(orientation: orientation)
        }
        // If no virtual display exists, create a default display and immediately split it
        let defaultPreset = DisplayPreset.default1080p
        if let dID = VirtualDisplayManager.shared.createSilentDisplay(preset: defaultPreset) {
            let tc = TiledWindowController(initialDisplayID: dID, preset: defaultPreset)
            tiledController = tc
            return tc.splitTile(orientation: orientation)
        }
        return false
    }

    public func closeActiveTile() {
        tiledController?.closeActiveTile()
    }
    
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

    public func setAlwaysOnTop(_ enabled: Bool) {
        let level: NSWindow.Level = enabled ? .floating : .normal
        windows.values.forEach { $0.window?.level = level }
        tiledController?.window?.level = level
    }
}
