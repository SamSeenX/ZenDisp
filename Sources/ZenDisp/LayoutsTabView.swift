import Cocoa

public final class LayoutsTabView: NSView {
    public override var isFlipped: Bool { true }
    
    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setupUI()
        NotificationCenter.default.addObserver(self, selector: #selector(refreshUI), name: PresetManager.didChangeNotification, object: nil)
    }
    
    @objc private func refreshUI() {
        subviews.forEach { $0.removeFromSuperview() }
        setupUI()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        let sectionHeader = NSTextField(labelWithString: "SPLIT SCREEN TEMPLATES")
        sectionHeader.font = NSFont.systemFont(ofSize: 11, weight: .bold)
        sectionHeader.textColor = NSColor(red: 0.44, green: 0.78, blue: 1.0, alpha: 1.0)
        sectionHeader.frame = NSRect(x: 10, y: 4, width: 350, height: 20)
        addSubview(sectionHeader)
        
        let desc = NSTextField(wrappingLabelWithString: "Launch unified single-window multi-screen layouts with customized split ratios (such as 70:30 for YouTube and Code). Each template launches instantly into a Tiled Studio window.")
        desc.frame = NSRect(x: 10, y: 28, width: 520, height: 36)
        desc.font = NSFont.systemFont(ofSize: 12)
        desc.textColor = NSColor(white: 0.85, alpha: 1.0)
        addSubview(desc)
        
        var yPos: CGFloat = 75
        for (index, template) in PresetManager.shared.splitTemplates.enumerated() {
            let card = NSView(frame: NSRect(x: 10, y: yPos, width: 520, height: 64))
            card.wantsLayer = true
            card.layer?.cornerRadius = 10
            card.layer?.borderWidth = 1.0
            card.layer?.borderColor = NSColor(white: 0.32, alpha: 0.65).cgColor
            card.layer?.backgroundColor = NSColor(white: 0.16, alpha: 0.92).cgColor
            
            let icon = NSImageView(frame: NSRect(x: 16, y: 19, width: 26, height: 26))
            icon.image = NSImage(systemSymbolName: "rectangle.split.2x1.fill", accessibilityDescription: nil)
            icon.contentTintColor = NSColor(red: 0.44, green: 0.78, blue: 1.0, alpha: 1.0)
            card.addSubview(icon)
            
            let title = NSTextField(labelWithString: template.name)
            title.font = NSFont.systemFont(ofSize: 14, weight: .bold)
            title.textColor = .white
            title.frame = NSRect(x: 52, y: 11, width: 350, height: 22)
            card.addSubview(title)
            
            let sub = NSTextField(labelWithString: template.subtitle.isEmpty ? "\(template.orientation) split" : template.subtitle)
            sub.font = NSFont.systemFont(ofSize: 11, weight: .medium)
            sub.textColor = NSColor(white: 0.85, alpha: 1.0)
            sub.frame = NSRect(x: 52, y: 34, width: 350, height: 18)
            card.addSubview(sub)
            
            let btn = NSButton(image: NSImage(systemSymbolName: "play.circle.fill", accessibilityDescription: "Launch")!, target: self, action: #selector(launchTemplateFromBtn(_:)))
            btn.bezelStyle = .inline
            btn.isBordered = false
            btn.contentTintColor = NSColor(red: 0.44, green: 0.78, blue: 1.0, alpha: 1.0)
            btn.toolTip = "Launch"
            btn.tag = index
            btn.frame = NSRect(x: 420, y: 16, width: 32, height: 32)
            card.addSubview(btn)
            
            let delBtn = NSButton(image: NSImage(systemSymbolName: "trash.circle.fill", accessibilityDescription: "Delete Template")!, target: self, action: #selector(deleteTemplateFromBtn(_:)))
            delBtn.bezelStyle = .inline
            delBtn.isBordered = false
            delBtn.contentTintColor = NSColor.systemRed
            delBtn.toolTip = "Delete Template"
            delBtn.tag = index
            delBtn.frame = NSRect(x: 462, y: 16, width: 32, height: 32)
            delBtn.isEnabled = index >= 3
            card.addSubview(delBtn)
            
            addSubview(card)
            yPos += 74
        }
    }
    
    @objc private func launchTemplateFromBtn(_ sender: NSButton) {
        let templates = PresetManager.shared.splitTemplates
        if sender.tag >= 0 && sender.tag < templates.count {
            PresetManager.shared.launchSplitTemplate(templates[sender.tag])
        }
    }
    
    @objc private func deleteTemplateFromBtn(_ sender: NSButton) {
        let templates = PresetManager.shared.splitTemplates
        if sender.tag >= 0 && sender.tag < templates.count {
            PresetManager.shared.removeSplitTemplate(id: templates[sender.tag].id)
        }
    }
}
