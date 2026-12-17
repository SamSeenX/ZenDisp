import Cocoa

final class PermissionBannerCard: NSView {
    override var isFlipped: Bool { true }
    private let granted: Bool

    init(granted: Bool) {
        self.granted = granted
        super.init(frame: NSRect(x: 0, y: 0, width: 316, height: 36))
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        let accent: NSColor = granted ? .systemGreen : ThemeManager.warningAmber
        wantsLayer = true
        layer?.cornerRadius = 8
        layer?.borderWidth = 1.0
        layer?.borderColor = accent.withAlphaComponent(granted ? 0.45 : 0.65).cgColor
        layer?.backgroundColor = accent.withAlphaComponent(0.10).cgColor

        widthAnchor.constraint(equalToConstant: 316).isActive = true
        heightAnchor.constraint(equalToConstant: 36).isActive = true

        let led = NSView(frame: NSRect(x: 12, y: 13, width: 10, height: 10))
        led.wantsLayer = true
        led.layer?.cornerRadius = 5
        led.layer?.backgroundColor = accent.cgColor
        led.layer?.shadowColor = accent.cgColor
        led.layer?.shadowOffset = .zero
        led.layer?.shadowRadius = 4
        led.layer?.shadowOpacity = 0.85
        addSubview(led)

        let title = NSTextField(labelWithString: "Access Permission")
        title.font = NSFont.systemFont(ofSize: 11.5, weight: .semibold)
        title.textColor = ThemeManager.labelColor
        title.frame = NSRect(x: 30, y: 9, width: 196, height: 18)
        addSubview(title)

        if !granted {
            let btn = NSButton(title: "Fix", target: self, action: #selector(fixClicked))
            btn.bezelStyle = .rounded
            btn.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
            btn.frame = NSRect(x: 244, y: 6, width: 62, height: 24)
            addSubview(btn)
        }
    }

    @objc private func fixClicked() {
        PermissionPromptController.shared.openSecuritySettings()
    }
}
