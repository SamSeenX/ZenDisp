import Cocoa

public final class StreamHUDOverlayView: NSView {
    public var onDismiss: (() -> Void)?
    private var fadeTimer: Timer?
    private var cursorDismissTimer: Timer?
    private let container = NSVisualEffectView()
    private let stack = NSStackView()
    private let fullScreenRow = NSStackView()
    private let releaseRow = NSStackView()
    private let warpRow = NSStackView()
    private let warpBadge = NSTextField(labelWithString: "")
    private let warpLabel = NSTextField(labelWithString: "")
    private let splitRow = NSStackView()
    private let dismissRow = NSStackView()
    public private(set) var isManuallyDismissed = false

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupUI()
    }

    public required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        wantsLayer = true
        container.translatesAutoresizingMaskIntoConstraints = false
        container.material = .hudWindow
        container.state = .active
        container.wantsLayer = true
        container.layer?.cornerRadius = 10
        container.layer?.masksToBounds = true
        container.layer?.borderWidth = 1
        container.layer?.borderColor = NSColor(white: 1.0, alpha: 0.15).cgColor
        addSubview(container)

        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 5
        container.addSubview(stack)

        let closeBtn = NSButton(image: NSImage(systemSymbolName: "xmark.circle.fill", accessibilityDescription: "Close")!, target: self, action: #selector(closeClicked))
        closeBtn.bezelStyle = .inline
        closeBtn.isBordered = false
        closeBtn.contentTintColor = NSColor(white: 0.7, alpha: 0.8)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(closeBtn)

        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: leadingAnchor),
            container.trailingAnchor.constraint(equalTo: trailingAnchor),
            container.topAnchor.constraint(equalTo: topAnchor),
            container.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            closeBtn.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            closeBtn.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -6),
            closeBtn.widthAnchor.constraint(equalToConstant: 16),
            closeBtn.heightAnchor.constraint(equalToConstant: 16)
        ])

        configureRow(fullScreenRow, key: "⎋", label: "Exit Full Screen")
        configureRow(releaseRow, key: "⌃⎋", label: "Release Cursor")
        configureDynamicWarpRow()
        configureRow(splitRow, key: "⌃⌥V / ⌃⌥H", label: "Split Vert / Horiz")
        configureRow(dismissRow, key: "⌥D", label: "Dismiss HUD")
        [fullScreenRow, releaseRow, warpRow, splitRow, dismissRow].forEach { stack.addArrangedSubview($0) }
    }

    private func makeBadge(_ text: String) -> NSTextField {
        let b = NSTextField(labelWithString: " \(text) ")
        b.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .bold)
        b.textColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0)
        b.wantsLayer = true
        b.layer?.backgroundColor = NSColor(white: 0.12, alpha: 0.85).cgColor
        b.layer?.cornerRadius = 4
        b.layer?.borderWidth = 0.5
        b.layer?.borderColor = NSColor(white: 1.0, alpha: 0.2).cgColor
        return b
    }

    private func configureRow(_ row: NSStackView, key: String, label: String) {
        row.orientation = .horizontal
        row.spacing = 8
        let lbl = NSTextField(labelWithString: label)
        lbl.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        lbl.textColor = NSColor(white: 0.9, alpha: 1.0)
        row.addArrangedSubview(makeBadge(key))
        row.addArrangedSubview(lbl)
    }

    private func configureDynamicWarpRow() {
        warpRow.orientation = .horizontal
        warpRow.spacing = 8
        warpBadge.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .bold)
        warpBadge.textColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0)
        warpBadge.wantsLayer = true
        warpBadge.layer?.backgroundColor = NSColor(white: 0.12, alpha: 0.85).cgColor
        warpBadge.layer?.cornerRadius = 4
        warpBadge.layer?.borderWidth = 0.5
        warpBadge.layer?.borderColor = NSColor(white: 1.0, alpha: 0.2).cgColor
        warpLabel.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        warpLabel.textColor = NSColor(white: 0.9, alpha: 1.0)
        warpRow.addArrangedSubview(warpBadge)
        warpRow.addArrangedSubview(warpLabel)
    }

    @objc private func closeClicked() { dismiss() }

    public func updateState(isFullScreen: Bool, isCursorOutside: Bool, screenNumber: Int, totalScreens: Int) {
        guard !isManuallyDismissed else {
            isHidden = true
            return
        }
        fullScreenRow.isHidden = !isFullScreen
        warpRow.isHidden = !isCursorOutside
        warpBadge.stringValue = totalScreens > 1 ? " ⌃⌥\(screenNumber) " : " ⌃⌥W "
        warpLabel.stringValue = totalScreens > 1 ? "Warp to Screen \(screenNumber)" : "Warp to Center"

        if isFullScreen || isCursorOutside {
            cursorDismissTimer?.invalidate()
            cursorDismissTimer = nil
            if isHidden || alphaValue == 0 {
                isHidden = false
                NSAnimationContext.runAnimationGroup { ctx in ctx.duration = 0.2; self.animator().alphaValue = 1.0 }
            }
        } else if cursorDismissTimer == nil && !isHidden && alphaValue > 0 {
            cursorDismissTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { [weak self] _ in
                self?.fadeOut(duration: 0.8)
                self?.cursorDismissTimer = nil
            }
        }
    }

    public func showCornerTrigger(seconds: TimeInterval = 10.0) {
        cursorDismissTimer?.invalidate()
        cursorDismissTimer = nil
        fadeTimer?.invalidate()
        isManuallyDismissed = false
        isHidden = false
        NSAnimationContext.runAnimationGroup { ctx in ctx.duration = 0.2; self.animator().alphaValue = 1.0 }
        fadeTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
            self?.fadeOut(duration: 0.8)
        }
    }

    public func startFullScreenAutoFade(seconds: TimeInterval = 10.0) {
        showCornerTrigger(seconds: seconds)
    }

    public func dismiss() {
        isManuallyDismissed = true
        fadeTimer?.invalidate()
        cursorDismissTimer?.invalidate()
        fadeOut(duration: 0.2)
        onDismiss?()
    }

    public func resetDismissal() { isManuallyDismissed = false }

    private func fadeOut(duration: TimeInterval) {
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = duration
            self.animator().alphaValue = 0.0
        }, completionHandler: {
            if self.alphaValue == 0 { self.isHidden = true }
        })
    }
}
