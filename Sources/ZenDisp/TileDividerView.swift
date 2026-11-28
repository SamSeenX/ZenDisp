import Cocoa

public protocol TileDividerDelegate: AnyObject {
    func dividerWillStartDrag(node: TileNode)
    func dividerDidDrag(node: TileNode, newRatio: CGFloat)
    func dividerDidEndDrag(node: TileNode)
}

public final class TileDividerView: NSView {
    public override var isFlipped: Bool { true }
    private let orientation: TileSplitOrientation
    private let node: TileNode
    private weak var delegate: TileDividerDelegate?
    private var isDragging = false
    private var parentBounds: NSRect = .zero

    public init(orientation: TileSplitOrientation, node: TileNode, delegate: TileDividerDelegate) {
        self.orientation = orientation
        self.node = node
        self.delegate = delegate
        super.init(frame: .zero)
        setupLayer()
    }

    public required init?(coder: NSCoder) { fatalError() }

    private func setupLayer() {
        wantsLayer = true
        layer?.backgroundColor = NSColor(white: 0.25, alpha: 0.85).cgColor
        let cursor: NSCursor = (orientation == .vertical) ? .resizeLeftRight : .resizeUpDown
        addCursorRect(bounds, cursor: cursor)
    }

    public override func resetCursorRects() {
        let cursor: NSCursor = (orientation == .vertical) ? .resizeLeftRight : .resizeUpDown
        addCursorRect(bounds, cursor: cursor)
    }

    public override func mouseDown(with event: NSEvent) {
        guard let pView = superview else { return }
        isDragging = true
        parentBounds = pView.bounds
        layer?.backgroundColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0).cgColor
        delegate?.dividerWillStartDrag(node: node)
    }

    public override func mouseDragged(with event: NSEvent) {
        guard isDragging, let pView = superview else { return }
        let loc = pView.convert(event.locationInWindow, from: nil)
        var newRatio: CGFloat = 0.5
        let nodeRect = pView.bounds
        if orientation == .vertical {
            newRatio = (loc.x - nodeRect.origin.x) / max(nodeRect.width, 1)
        } else {
            newRatio = (loc.y - nodeRect.origin.y) / max(nodeRect.height, 1)
        }
        let clamped = max(0.15, min(0.85, newRatio))
        node.splitRatio = clamped
        delegate?.dividerDidDrag(node: node, newRatio: clamped)
    }

    public override func mouseUp(with event: NSEvent) {
        guard isDragging else { return }
        isDragging = false
        layer?.backgroundColor = NSColor(white: 0.25, alpha: 0.85).cgColor
        delegate?.dividerDidEndDrag(node: node)
    }
}
