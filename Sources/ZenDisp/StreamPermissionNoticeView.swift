import Cocoa

final class StreamPermissionNoticeView: NSView {
    override var isFlipped: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: NSRect(x: 0, y: 0, width: 380, height: 160))
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        wantsLayer = true
        layer?.cornerRadius = 10
        layer?.backgroundColor = ThemeManager.cardBackground.cgColor
        layer?.borderWidth = 1.0
        layer?.borderColor = ThemeManager.warningAmber.cgColor
        translatesAutoresizingMaskIntoConstraints = false

        let icon = NSImageView()
        icon.image = NSImage(systemSymbolName: "lock.shield", accessibilityDescription: nil)
        icon.contentTintColor = ThemeManager.warningAmber
        icon.translatesAutoresizingMaskIntoConstraints = false
        addSubview(icon)

        let title = NSTextField(labelWithString: "Screen Recording Permission Required")
        title.font = NSFont.systemFont(ofSize: 13, weight: .bold)
        title.textColor = ThemeManager.labelColor
        title.alignment = .center
        title.translatesAutoresizingMaskIntoConstraints = false
        addSubview(title)

        let sub = NSTextField(wrappingLabelWithString: "Enable ZenDisp in System Settings > Privacy & Security, then Quit & Reopen.")
        sub.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        sub.textColor = ThemeManager.secondaryLabelColor
        sub.alignment = .center
        sub.translatesAutoresizingMaskIntoConstraints = false
        addSubview(sub)

        let btn = NSButton(title: "Open System Settings", target: self, action: #selector(openSettings))
        btn.bezelStyle = .rounded
        btn.translatesAutoresizingMaskIntoConstraints = false
        addSubview(btn)

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 380),
            heightAnchor.constraint(equalToConstant: 160),
            icon.centerXAnchor.constraint(equalTo: centerXAnchor),
            icon.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            icon.widthAnchor.constraint(equalToConstant: 28),
            icon.heightAnchor.constraint(equalToConstant: 28),
            title.centerXAnchor.constraint(equalTo: centerXAnchor),
            title.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 8),
            sub.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            sub.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            btn.centerXAnchor.constraint(equalTo: centerXAnchor),
            btn.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 12)
        ])
    }

    @objc private func openSettings() {
        PermissionPromptController.shared.showPromptIfNeeded(force: true)
    }
}
