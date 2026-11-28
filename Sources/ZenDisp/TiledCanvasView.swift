import Cocoa

public final class TiledCanvasView: NSView, TileDividerDelegate {
    public override var isFlipped: Bool { true }
    public let rootNode: TileNode
    private var streamViews: [CGDirectDisplayID: StreamView] = [:]
    private var dividerViews: [UUID: TileDividerView] = [:]
    private let guideOverlay = TileResizeGuideView()
    public var onLayoutChange: (() -> Void)?
    public var onDividerEndDrag: ((TileNode) -> Void)?
    public var onCornerHover: (() -> Void)?

    public init(rootNode: TileNode) {
        self.rootNode = rootNode
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = NSColor.black.cgColor
        addSubview(guideOverlay)
    }

    public required init?(coder: NSCoder) { fatalError() }

    public func rebuildLayout(restartStreams: Bool = false) {
        subviews.forEach { $0.removeFromSuperview() }
        dividerViews.removeAll()
        layoutNode(rootNode, in: bounds, restartStreams: restartStreams)
        onLayoutChange?()
    }

    private func layoutNode(_ node: TileNode, in rect: NSRect, restartStreams: Bool) {
        if node.isLeaf {
            guard let dID = node.displayID else { return }
            let sv: StreamView
            if let existing = streamViews[dID] {
                sv = existing
                if restartStreams {
                    sv.startCapture(displayID: dID) { _ in }
                }
            } else {
                sv = StreamView(frame: rect)
                streamViews[dID] = sv
                sv.startCapture(displayID: dID) { _ in }
            }
            sv.frame = rect
            addSubview(sv)
            return
        }

        guard let orientation = node.splitOrientation,
              let first = node.firstChild,
              let second = node.secondChild else { return }

        let (r1, r2) = TileNode.calculateChildRects(for: rect, orientation: orientation, ratio: node.splitRatio)
        layoutNode(first, in: r1, restartStreams: restartStreams)
        layoutNode(second, in: r2, restartStreams: restartStreams)

        let divThickness: CGFloat = 4.0
        let divRect: NSRect
        if orientation == .vertical {
            divRect = NSRect(x: r1.maxX - 2, y: rect.origin.y, width: divThickness, height: rect.height)
        } else {
            divRect = NSRect(x: rect.origin.x, y: r1.maxY - 2, width: rect.width, height: divThickness)
        }

        let divider = TileDividerView(orientation: orientation, node: node, delegate: self)
        divider.frame = divRect
        dividerViews[node.id] = divider
        addSubview(divider)
        sortSubviews({ (v1, v2, _) -> ComparisonResult in
            if v1 is TileDividerView { return .orderedDescending }
            if v2 is TileDividerView { return .orderedAscending }
            return .orderedSame
        }, context: nil)
    }

    public override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach { removeTrackingArea($0) }
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .activeAlways, .inVisibleRect], owner: self, userInfo: nil))
    }

    public override func mouseMoved(with event: NSEvent) {
        super.mouseMoved(with: event)
        let loc = convert(event.locationInWindow, from: nil)
        if loc.x > bounds.width - 70 && loc.y > bounds.height - 70 {
            onCornerHover?()
        }
    }

    public override func resizeSubviews(withOldSize oldSize: NSSize) {
        super.resizeSubviews(withOldSize: oldSize)
        rebuildLayout()
    }

    public func dividerWillStartDrag(node: TileNode) {
        guard let orientation = node.splitOrientation else { return }
        guideOverlay.update(orientation: orientation, ratio: node.splitRatio, in: bounds, totalW: node.allocatedWidth, totalH: node.allocatedHeight)
        addSubview(guideOverlay)
    }

    public func dividerDidDrag(node: TileNode, newRatio: CGFloat) {
        guard let orientation = node.splitOrientation else { return }
        guideOverlay.update(orientation: orientation, ratio: newRatio, in: bounds, totalW: node.allocatedWidth, totalH: node.allocatedHeight)
    }

    public func dividerDidEndDrag(node: TileNode) {
        guideOverlay.dismiss()
        onDividerEndDrag?(node)
    }

    public func removeDisplayView(for id: CGDirectDisplayID) {
        if let sv = streamViews.removeValue(forKey: id) {
            sv.stopCapture()
            sv.removeFromSuperview()
        }
    }

    public func closeAll() {
        for (_, sv) in streamViews {
            sv.stopCapture()
            sv.removeFromSuperview()
        }
        streamViews.removeAll()
    }
}
