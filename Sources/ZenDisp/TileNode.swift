import Cocoa

public enum TileSplitOrientation {
    case horizontal // Top / Bottom
    case vertical   // Left | Right
}

public final class TileNode {
    public let id = UUID()
    public var displayID: CGDirectDisplayID?
    public var splitOrientation: TileSplitOrientation?
    public var splitRatio: CGFloat = 0.50
    public var firstChild: TileNode?
    public var secondChild: TileNode?
    public weak var parent: TileNode?
    public var allocatedWidth: UInt
    public var allocatedHeight: UInt

    public init(displayID: CGDirectDisplayID? = nil, width: UInt = 1920, height: UInt = 1080) {
        self.displayID = displayID
        self.allocatedWidth = width
        self.allocatedHeight = height
    }

    public var isLeaf: Bool {
        return firstChild == nil && secondChild == nil
    }

    public var depth: Int {
        var d = 1
        var curr = parent
        while let p = curr {
            d += 1
            curr = p.parent
        }
        return d
    }

    public func findLeaf(containing point: CGPoint, in rect: NSRect) -> TileNode? {
        guard rect.contains(point) else { return nil }
        if isLeaf { return self }
        guard let orientation = splitOrientation, let first = firstChild, let second = secondChild else { return nil }
        let (firstRect, secondRect) = TileNode.calculateChildRects(for: rect, orientation: orientation, ratio: splitRatio)
        return first.findLeaf(containing: point, in: firstRect) ?? second.findLeaf(containing: point, in: secondRect)
    }

    public func findNode(displayID: CGDirectDisplayID) -> TileNode? {
        if self.displayID == displayID { return self }
        if let f = firstChild?.findNode(displayID: displayID) { return f }
        if let s = secondChild?.findNode(displayID: displayID) { return s }
        return nil
    }

    public func allLeafDisplays() -> [CGDirectDisplayID] {
        return allLeafNodes().compactMap { $0.displayID }
    }

    public func allLeafNodes() -> [TileNode] {
        if isLeaf { return [self] }
        var list: [TileNode] = []
        if let f = firstChild { list.append(contentsOf: f.allLeafNodes()) }
        if let s = secondChild { list.append(contentsOf: s.allLeafNodes()) }
        return list
    }

    public static func calculateChildRects(for rect: NSRect, orientation: TileSplitOrientation, ratio: CGFloat) -> (NSRect, NSRect) {
        let dividerThickness: CGFloat = 4.0
        let r = max(0.15, min(0.85, ratio))
        switch orientation {
        case .vertical:
            let w1 = (rect.width - dividerThickness) * r
            let w2 = rect.width - dividerThickness - w1
            let r1 = NSRect(x: rect.origin.x, y: rect.origin.y, width: w1, height: rect.height)
            let r2 = NSRect(x: rect.origin.x + w1 + dividerThickness, y: rect.origin.y, width: w2, height: rect.height)
            return (r1, r2)
        case .horizontal:
            let h1 = (rect.height - dividerThickness) * r
            let h2 = rect.height - dividerThickness - h1
            let r1 = NSRect(x: rect.origin.x, y: rect.origin.y, width: rect.width, height: h1)
            let r2 = NSRect(x: rect.origin.x, y: rect.origin.y + h1 + dividerThickness, width: rect.width, height: h2)
            return (r1, r2)
        }
    }
}
