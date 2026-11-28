import Cocoa

public final class TileResizeGuideView: NSView {
    public override var isFlipped: Bool { true }
    private let panel1 = NSView()
    private let panel2 = NSView()
    private let bar = NSView()
    private let label1 = NSTextField(labelWithString: "")
    private let label2 = NSTextField(labelWithString: "")

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupLayers()
    }

    public required init?(coder: NSCoder) { fatalError() }

    private func setupLayers() {
        wantsLayer = true
        layer?.backgroundColor = NSColor(white: 0.05, alpha: 0.75).cgColor

        for p in [panel1, panel2] {
            p.wantsLayer = true
            p.layer?.cornerRadius = 8
            p.layer?.backgroundColor = NSColor(white: 0.15, alpha: 0.90).cgColor
            p.layer?.borderWidth = 1.5
            p.layer?.borderColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 0.85).cgColor
            addSubview(p)
        }

        bar.wantsLayer = true
        bar.layer?.backgroundColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0).cgColor
        bar.layer?.cornerRadius = 2
        addSubview(bar)

        for (lbl, p) in [(label1, panel1), (label2, panel2)] {
            lbl.font = NSFont.systemFont(ofSize: 14, weight: .bold)
            lbl.textColor = .white
            lbl.alignment = .center
            lbl.translatesAutoresizingMaskIntoConstraints = false
            p.addSubview(lbl)
            NSLayoutConstraint.activate([
                lbl.centerXAnchor.constraint(equalTo: p.centerXAnchor),
                lbl.centerYAnchor.constraint(equalTo: p.centerYAnchor)
            ])
        }
        isHidden = true
    }

    public func update(orientation: TileSplitOrientation, ratio: CGFloat, in bounds: NSRect, totalW: UInt, totalH: UInt) {
        frame = bounds
        isHidden = false
        let (r1, r2) = TileNode.calculateChildRects(for: bounds, orientation: orientation, ratio: ratio)
        panel1.frame = r1.insetBy(dx: 4, dy: 4)
        panel2.frame = r2.insetBy(dx: 4, dy: 4)

        let divThickness: CGFloat = 4.0
        if orientation == .vertical {
            bar.frame = NSRect(x: r1.maxX - 1, y: bounds.origin.y, width: divThickness, height: bounds.height)
            let w1 = UInt(round(Double(totalW) * Double(ratio)))
            let w2 = totalW - w1
            label1.stringValue = "\(Int(round(ratio * 100)))%\n\(w1) × \(totalH)"
            label2.stringValue = "\(Int(round((1 - ratio) * 100)))%\n\(w2) × \(totalH)"
        } else {
            bar.frame = NSRect(x: bounds.origin.x, y: r1.maxY - 1, width: bounds.width, height: divThickness)
            let h1 = UInt(round(Double(totalH) * Double(ratio)))
            let h2 = totalH - h1
            label1.stringValue = "\(Int(round(ratio * 100)))%\n\(totalW) × \(h1)"
            label2.stringValue = "\(Int(round((1 - ratio) * 100)))%\n\(totalW) × \(h2)"
        }
    }

    public func dismiss() {
        isHidden = true
    }
}
