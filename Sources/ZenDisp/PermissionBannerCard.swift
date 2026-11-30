import Cocoa

final class PermissionBannerCard: NSView {
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: NSRect(x: 0, y: 0, width: 316, height: 60))
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        wantsLayer = true
        layer?.cornerRadius = 8
        layer?.borderWidth = 1.0
        layer?.borderColor = ThemeManager.warningAmber.withAlphaComponent(0.6).cgColor
        layer?.backgroundColor = ThemeManager.warningAmber.withAlphaComponent(0.12).cgColor

        widthAnchor.constraint(equalToConstant: 316).isActive = true
        heightAnchor.constraint(equalToConstant: 60).isActive = true

        let icon = NSImageView(frame: NSRect(x: 10, y: 19, width: 22, height: 22))
        icon.image = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil)
        icon.contentTintColor = ThemeManager.warningAmber
        addSubview(icon)

        let title = NSTextField(labelWithString: "Permission Required")
        title.font = NSFont.systemFont(ofSize: 12, weight: .bold)
        title.textColor = ThemeManager.labelColor
        title.frame = NSRect(x: 38, y: 11, width: 180, height: 18)
        addSubview(title)

        let sub = NSTextField(labelWithString: "Enable Screen Recording")
        sub.font = NSFont.systemFont(ofSize: 10, weight: .regular)
        sub.textColor = ThemeManager.secondaryLabelColor
        sub.frame = NSRect(x: 38, y: 31, width: 180, height: 16)
        addSubview(sub)

        let btn = NSButton(title: "Fix", target: self, action: #selector(fixClicked))
        btn.bezelStyle = .rounded
        btn.font = NSFont.systemFont(ofSize: 11, weight: .semibold)
        btn.frame = NSRect(x: 236, y: 15, width: 70, height: 28)
        addSubview(btn)
    }

    @objc private func fixClicked() {
        PermissionPromptController.shared.showPromptIfNeeded(force: true)
    }
}
