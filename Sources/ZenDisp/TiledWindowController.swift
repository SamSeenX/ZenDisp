import Cocoa

public final class TiledWindowController: NSWindowController, NSWindowDelegate {
    public let rootNode: TileNode
    private let canvasView: TiledCanvasView
    private let hudOverlay: StreamHUDOverlayView
    private let storageKey: String

    public init(initialDisplayID: CGDirectDisplayID, preset: DisplayPreset, storageKey: String = "TiledWindow") {
        self.rootNode = TileNode(displayID: initialDisplayID, width: preset.width, height: preset.height)
        self.canvasView = TiledCanvasView(rootNode: rootNode)
        self.hudOverlay = StreamHUDOverlayView(frame: .zero)
        self.storageKey = storageKey

        let w = CGFloat(preset.width > preset.height ? 1152 : 648)
        let h = CGFloat(Double(w) * Double(preset.height) / Double(preset.width))
        let initialRect = WindowStateManager.shared.savedFrame(for: storageKey) ?? NSRect(x: 100, y: 100, width: w, height: h)

        let window = NSWindow(contentRect: initialRect, styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "ZenDisp - Tiled Studio"
        window.isReleasedWhenClosed = false
        window.backgroundColor = .black
        window.level = .floating
        window.collectionBehavior = [.fullScreenPrimary]
        window.minSize = NSSize(width: 320, height: 240)

        super.init(window: window)
        window.delegate = self
        setupContentView()
        window.makeKeyAndOrderFront(nil)
    }

    public required init?(coder: NSCoder) { fatalError() }

    private func setupContentView() {
        guard let win = window else { return }
        let root = NSView(frame: win.contentView?.bounds ?? .zero)
        root.autoresizingMask = [.width, .height]
        canvasView.frame = root.bounds
        canvasView.autoresizingMask = [.width, .height]
        root.addSubview(canvasView)

        hudOverlay.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(hudOverlay)
        NSLayoutConstraint.activate([
            hudOverlay.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -16),
            hudOverlay.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -16),
            hudOverlay.widthAnchor.constraint(lessThanOrEqualToConstant: 240)
        ])
        win.contentView = root
        canvasView.onDividerEndDrag = { [weak self] node in
            self?.handleDividerEndDrag(node: node)
        }
        canvasView.onCornerHover = { [weak self] in
            self?.hudOverlay.showCornerTrigger(seconds: 10.0)
        }
        canvasView.rebuildLayout()
        hudOverlay.showCornerTrigger(seconds: 10.0)
    }

    public func refreshStreams() {
        canvasView.rebuildLayout(restartStreams: true)
    }

    public func splitTile(underMousePoint: CGPoint? = nil, orientation: TileSplitOrientation, ratio: CGFloat = 0.50) -> Bool {
        guard rootNode.allLeafDisplays().count < 6 else { return false }
        var targetNode = resolveTargetNode(at: underMousePoint)
        if targetNode == nil || targetNode?.isLeaf == false {
            targetNode = rootNode.allLeafNodes().first
        }
        guard let leaf = targetNode, leaf.isLeaf, leaf.depth <= 3, let currentID = leaf.displayID else { return false }
        guard let preset = VirtualDisplayManager.shared.preset(for: currentID) else { return false }

        let r = max(0.15, min(0.85, ratio))
        let w = leaf.allocatedWidth
        let h = leaf.allocatedHeight
        let w1: UInt = orientation == .vertical ? max(320, UInt(round(Double(w) * Double(r)))) : w
        let w2: UInt = orientation == .vertical ? max(320, w - w1) : w
        let h1: UInt = orientation == .horizontal ? max(240, UInt(round(Double(h) * Double(r)))) : h
        let h2: UInt = orientation == .horizontal ? max(240, h - h1) : h

        let childPreset = DisplayPreset(width: w2, height: h2, refreshRate: preset.refreshRate, name: "\(preset.name) Tile", isCustom: true, scaleFactor: preset.scaleFactor)
        guard let newID = VirtualDisplayManager.shared.createSilentDisplay(preset: childPreset) else { return false }
        _ = VirtualDisplayManager.shared.updateResolution(for: currentID, width: w1, height: h1)
        TileTopologyManager.alignDisplays(primaryID: currentID, secondaryID: newID, orientation: orientation, width: w1, height: h1)
        leaf.displayID = nil; leaf.splitOrientation = orientation; leaf.splitRatio = r
        let c1 = TileNode(displayID: currentID, width: w1, height: h1)
        let c2 = TileNode(displayID: newID, width: w2, height: h2)
        c1.parent = leaf; c2.parent = leaf
        leaf.firstChild = c1; leaf.secondChild = c2

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.canvasView.rebuildLayout(restartStreams: true)
        }
        updateTitle()
        return true
    }

    private func handleDividerEndDrag(node: TileNode) {
        guard let orientation = node.splitOrientation, let c1 = node.firstChild, let c2 = node.secondChild else { return }
        if orientation == .vertical {
            let w1 = max(320, UInt(round(Double(node.allocatedWidth) * Double(node.splitRatio))))
            let w2 = max(320, node.allocatedWidth - w1)
            c1.allocatedWidth = w1; c1.allocatedHeight = node.allocatedHeight
            c2.allocatedWidth = w2; c2.allocatedHeight = node.allocatedHeight
        } else {
            let h1 = max(240, UInt(round(Double(node.allocatedHeight) * Double(node.splitRatio))))
            let h2 = max(240, node.allocatedHeight - h1)
            c1.allocatedWidth = node.allocatedWidth; c1.allocatedHeight = h1
            c2.allocatedWidth = node.allocatedWidth; c2.allocatedHeight = h2
        }
        if let id1 = c1.displayID { _ = VirtualDisplayManager.shared.updateResolution(for: id1, width: c1.allocatedWidth, height: c1.allocatedHeight) }
        if let id2 = c2.displayID { _ = VirtualDisplayManager.shared.updateResolution(for: id2, width: c2.allocatedWidth, height: c2.allocatedHeight) }
        if let id1 = c1.displayID, let id2 = c2.displayID {
            TileTopologyManager.alignDisplays(primaryID: id1, secondaryID: id2, orientation: orientation, width: c1.allocatedWidth, height: c1.allocatedHeight)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.canvasView.rebuildLayout(restartStreams: true)
        }
    }

    public func closeActiveTile(underMousePoint: CGPoint? = nil) {
        var targetNode = resolveTargetNode(at: underMousePoint)
        if targetNode == nil || targetNode?.isLeaf == false {
            targetNode = rootNode.allLeafNodes().last
        }
        guard let leaf = targetNode, leaf.isLeaf else { return }
        guard let parent = leaf.parent, let sibling = (parent.firstChild === leaf ? parent.secondChild : parent.firstChild) else {
            window?.performClose(nil)
            return
        }
        if let dID = leaf.displayID {
            canvasView.removeDisplayView(for: dID)
            VirtualDisplayManager.shared.teardownDisplay(id: dID)
        }
        parent.displayID = sibling.displayID
        parent.splitOrientation = sibling.splitOrientation
        parent.splitRatio = sibling.splitRatio
        parent.firstChild = sibling.firstChild
        parent.secondChild = sibling.secondChild
        parent.firstChild?.parent = parent
        parent.secondChild?.parent = parent

        canvasView.rebuildLayout()
        updateTitle()
    }

    private func resolveTargetNode(at pt: CGPoint?) -> TileNode? {
        guard let win = window else { return nil }
        let mouseLoc = pt ?? win.mouseLocationOutsideOfEventStream
        let localPt = canvasView.convert(mouseLoc, from: nil)
        return rootNode.findLeaf(containing: localPt, in: canvasView.bounds)
    }

    private func updateTitle() {
        let count = rootNode.allLeafDisplays().count
        window?.title = "ZenDisp - Tiled Studio (\(count) screens)"
    }

    public func windowWillClose(_ notification: Notification) {
        WindowStateManager.shared.saveFrame(window?.frame ?? .zero, for: storageKey)
        canvasView.closeAll()
        rootNode.allLeafDisplays().forEach { VirtualDisplayManager.shared.teardownDisplay(id: $0) }
        StreamWindowManager.shared.setTiledController(nil)
    }
}
