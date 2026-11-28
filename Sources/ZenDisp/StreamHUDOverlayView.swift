import Cocoa

public final class StreamHUDOverlayView: NSView {
    public var onDismiss: (() -> Void)?
    private var fadeTimer: Timer?
    private let container = NSVisualEffectView()
    private let stack = NSStackView()
    private let fullScreenRow = NSStackView()
    private let warpRow = NSStackView()
    private let warpBadge = NSTextField(labelWithString: "")
    private let warpLabel = NSTextField(labelWithString: "")
    private let dismissRow = NSStackView()
    public private(set) var isManuallyDismissed = false

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupUI()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        wantsLayer = true
        container.translatesAutoresizingMaskIntoConstraints = false
        container.material = .hudWindow
        container.blendingMode = .withinWindow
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
        stack.spacing = 6
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: leadingAnchor),
            container.trailingAnchor.constraint(equalTo: trailingAnchor),
            container.topAnchor.constraint(equalTo: topAnchor),
            container.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10)
        ])

        configureRow(fullScreenRow, key: "⎋ / ⌃⌘F", label: "Exit Full Screen")
        configureDynamicWarpRow()
        configureRow(dismissRow, key: "⌥D", label: "Dismiss HUD")

        stack.addArrangedSubview(fullScreenRow)
        stack.addArrangedSubview(warpRow)
        stack.addArrangedSubview(dismissRow)
    }

    private func configureRow(_ row: NSStackView, key: String, label: String) {
        row.orientation = .horizontal
        row.spacing = 8
        row.alignment = .centerY

        let keyBadge = NSTextField(labelWithString: " \(key) ")
        keyBadge.font = NSFont.monospacedSystemFont(ofSize: 10.5, weight: .bold)
        keyBadge.textColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0)
        keyBadge.wantsLayer = true
        keyBadge.layer?.backgroundColor = NSColor(white: 0.12, alpha: 0.85).cgColor
        keyBadge.layer?.cornerRadius = 4
        keyBadge.layer?.borderWidth = 0.5
        keyBadge.layer?.borderColor = NSColor(white: 1.0, alpha: 0.2).cgColor

        let descLabel = NSTextField(labelWithString: label)
        descLabel.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        descLabel.textColor = NSColor(white: 0.9, alpha: 1.0)

        row.addArrangedSubview(keyBadge)
        row.addArrangedSubview(descLabel)
    }

    private func configureDynamicWarpRow() {
        warpRow.orientation = .horizontal
        warpRow.spacing = 8
        warpRow.alignment = .centerY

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

    public func updateState(isFullScreen: Bool, isCursorOutside: Bool, screenNumber: Int, totalScreens: Int) {
        guard !isManuallyDismissed else {
            isHidden = true
            return
        }

        fullScreenRow.isHidden = !isFullScreen
        warpRow.isHidden = !isCursorOutside

        if totalScreens > 1 {
            warpBadge.stringValue = " ⌃⌥\(screenNumber) "
            warpLabel.stringValue = "Warp to Screen \(screenNumber)"
        } else {
            warpBadge.stringValue = " ⌃⌥W "
            warpLabel.stringValue = "Warp to Center"
        }

        let shouldShow = isFullScreen || isCursorOutside
        if shouldShow {
            if isHidden || alphaValue == 0 {
                isHidden = false
                NSAnimationContext.runAnimationGroup { ctx in
                    ctx.duration = 0.20
                    self.animator().alphaValue = 1.0
                }
            }
        } else {
            fadeOut(duration: 0.20)
        }
    }

    public func startFullScreenAutoFade(seconds: TimeInterval = 8.0) {
        fadeTimer?.invalidate()
        isManuallyDismissed = false
        isHidden = false
        alphaValue = 1.0
        fadeTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
            self?.fadeOut(duration: 0.8)
        }
    }

    public func dismiss() {
        isManuallyDismissed = true
        fadeTimer?.invalidate()
        fadeOut(duration: 0.2)
        onDismiss?()
    }

    public func resetDismissal() {
        isManuallyDismissed = false
    }

    private func fadeOut(duration: TimeInterval) {
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = duration
            self.animator().alphaValue = 0.0
        }, completionHandler: {
            if self.alphaValue == 0 {
                self.isHidden = true
            }
        })
    }
}
