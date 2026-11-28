import Cocoa

public final class StreamWindowController: NSWindowController, NSWindowDelegate {
    public let displayID: CGDirectDisplayID
    public let screenIndex: Int
    private let streamView: StreamView
    private let hudOverlay: StreamHUDOverlayView
    private let storageKey: String
    private var trackingTimer: Timer?
    
    public init(displayID: CGDirectDisplayID, title: String, width: UInt = 1920, height: UInt = 1080, index: Int, storageKey: String = "") {
        self.displayID = displayID
        self.screenIndex = index
        self.storageKey = storageKey
        let isPortrait = height > width
        let w: CGFloat = isPortrait ? 380 : (width * 2 == height * 3 ? 640 : 720)
        let h: CGFloat = CGFloat(Double(w) * Double(height) / Double(width))
        let screenW = NSScreen.main?.visibleFrame.width ?? 1440
        let screenH = NSScreen.main?.visibleFrame.height ?? 900
        let xPos = min(50 + CGFloat(index) * (w + 20), screenW - w - 20)
        let yPos = max(screenH - h - 60 - CGFloat(index * 20), 50)
        let defaultRect = NSRect(x: xPos, y: yPos, width: w, height: h)
        let initialRect = WindowStateManager.shared.savedFrame(for: storageKey) ?? defaultRect
        
        let window = NSWindow(
            contentRect: initialRect,
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "ZenDisp - \(title)"
        window.isReleasedWhenClosed = false
        window.backgroundColor = .black
        window.level = .floating
        window.collectionBehavior = [.fullScreenPrimary]
        window.contentAspectRatio = NSSize(width: Int(width), height: Int(height))
        window.minSize = NSSize(width: max(w * 0.4, 240), height: max(h * 0.4, 180))
        
        self.streamView = StreamView(frame: NSRect(x: 0, y: 0, width: initialRect.width, height: initialRect.height))
        self.hudOverlay = StreamHUDOverlayView(frame: .zero)
        super.init(window: window)
        window.delegate = self
        setupContentView()
        window.makeKeyAndOrderFront(nil)
        streamView.startCapture(displayID: displayID) { _ in }
        startCursorTracking()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupContentView() {
        guard let win = window else { return }
        let root = NSView(frame: win.contentView?.bounds ?? .zero)
        root.autoresizingMask = [.width, .height]
        streamView.frame = root.bounds
        streamView.autoresizingMask = [.width, .height]
        root.addSubview(streamView)

        hudOverlay.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(hudOverlay)
        NSLayoutConstraint.activate([
            hudOverlay.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -16),
            hudOverlay.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -16),
            hudOverlay.widthAnchor.constraint(lessThanOrEqualToConstant: 240)
        ])
        win.contentView = root
    }

    private func startCursorTracking() {
        trackingTimer?.invalidate()
        trackingTimer = Timer.scheduledTimer(withTimeInterval: 0.20, repeats: true) { [weak self] _ in
            self?.checkCursorState()
        }
    }

    private func checkCursorState() {
        guard let win = window, win.isVisible else { return }
        let bounds = CGDisplayBounds(displayID)
        let cursorLoc = CGEvent(source: nil)?.location ?? .zero
        let isOutside = !bounds.contains(cursorLoc)
        let isFS = win.styleMask.contains(.fullScreen)
        let total = VirtualDisplayManager.shared.activeCount
        hudOverlay.updateState(
            isFullScreen: isFS,
            isCursorOutside: isOutside,
            screenNumber: screenIndex + 1,
            totalScreens: total
        )
    }

    public func windowDidBecomeKey(_ notification: Notification) {
        hudOverlay.resetDismissal()
        checkCursorState()
    }
    
    public func closeStream() {
        trackingTimer?.invalidate()
        streamView.stopCapture()
        window?.orderOut(nil)
    }
    
    public func toggleFullScreen() {
        window?.toggleFullScreen(nil)
    }

    public func dismissHUD() {
        hudOverlay.dismiss()
    }
    
    public func windowDidEnterFullScreen(_ notification: Notification) {
        hudOverlay.startFullScreenAutoFade(seconds: 8.0)
    }

    public func windowDidExitFullScreen(_ notification: Notification) {
        hudOverlay.resetDismissal()
        checkCursorState()
    }

    public func windowDidMove(_ notification: Notification) {
        if let win = window, !storageKey.isEmpty {
            WindowStateManager.shared.saveFrame(win.frame, for: storageKey)
        }
    }
    
    public func windowDidEndLiveResize(_ notification: Notification) {
        if let win = window, !storageKey.isEmpty {
            WindowStateManager.shared.saveFrame(win.frame, for: storageKey)
        }
    }
    
    public func windowWillClose(_ notification: Notification) {
        trackingTimer?.invalidate()
        streamView.stopCapture()
        VirtualDisplayManager.shared.teardownDisplay(id: displayID)
    }
}
