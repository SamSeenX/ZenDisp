import Cocoa
import CoreImage

public final class BroadcastModalController: NSWindowController {
    public static let shared = BroadcastModalController()
    private let urlLabel = NSTextField(labelWithString: "")
    private let qrImageView = NSImageView()
    private let statusLabel = NSTextField(labelWithString: "")
    private let toggleBtn = NSButton()
    private var currentDisplayID: CGDirectDisplayID?

    private init() {
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 400),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        win.title = "ZenDisp Wireless Broadcast"
        win.isReleasedWhenClosed = false
        win.backgroundColor = NSColor(white: 0.10, alpha: 0.98)
        win.center()
        super.init(window: win)
        setupUI()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        guard let contentView = window?.contentView else { return }
        let header = NSTextField(labelWithString: "WIRELESS SECOND MONITOR")
        header.font = NSFont.systemFont(ofSize: 11, weight: .bold)
        header.textColor = NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0)
        header.frame = NSRect(x: 20, y: 355, width: 300, height: 20)
        contentView.addSubview(header)

        let sub = NSTextField(labelWithString: "Scan with iPad, iPhone, Android, or open in browser:")
        sub.font = NSFont.systemFont(ofSize: 11, weight: .medium)
        sub.textColor = NSColor(white: 0.8, alpha: 1.0)
        sub.frame = NSRect(x: 20, y: 332, width: 300, height: 20)
        contentView.addSubview(sub)

        qrImageView.frame = NSRect(x: 70, y: 130, width: 200, height: 200)
        qrImageView.wantsLayer = true
        qrImageView.layer?.cornerRadius = 10
        qrImageView.layer?.masksToBounds = true
        contentView.addSubview(qrImageView)

        urlLabel.font = NSFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        urlLabel.textColor = .white
        urlLabel.alignment = .center
        urlLabel.frame = NSRect(x: 20, y: 90, width: 300, height: 24)
        contentView.addSubview(urlLabel)

        statusLabel.font = NSFont.systemFont(ofSize: 11, weight: .regular)
        statusLabel.textColor = NSColor(white: 0.6, alpha: 1.0)
        statusLabel.alignment = .center
        statusLabel.frame = NSRect(x: 20, y: 64, width: 300, height: 18)
        contentView.addSubview(statusLabel)

        toggleBtn.title = "Stop Broadcast"
        toggleBtn.bezelStyle = .rounded
        toggleBtn.frame = NSRect(x: 95, y: 20, width: 150, height: 32)
        toggleBtn.target = self
        toggleBtn.action = #selector(toggleBroadcast)
        contentView.addSubview(toggleBtn)
    }

    public func show(for displayID: CGDirectDisplayID) {
        currentDisplayID = displayID
        if !BroadcastServer.shared.isRunning {
            _ = BroadcastServer.shared.start(displayID: displayID)
        }
        updateUI()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func updateUI() {
        let isRunning = BroadcastServer.shared.isRunning
        let url = BroadcastServer.shared.broadcastURL
        urlLabel.stringValue = isRunning ? url : "Broadcast Inactive"
        statusLabel.stringValue = isRunning ? "Zero install • Zero latency local network" : "Stopped"
        toggleBtn.title = isRunning ? "Stop Broadcast" : "Start Broadcast"

        if isRunning, let qr = generateQRCode(from: url) {
            qrImageView.image = qr
        } else {
            qrImageView.image = nil
        }
    }

    @objc private func toggleBroadcast() {
        if BroadcastServer.shared.isRunning {
            BroadcastServer.shared.stop()
        } else if let id = currentDisplayID {
            _ = BroadcastServer.shared.start(displayID: id)
        }
        updateUI()
    }

    private func generateQRCode(from string: String) -> NSImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(string.data(using: .utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        let scaled = output.transformed(by: transform)
        let rep = NSCIImageRep(ciImage: scaled)
        let img = NSImage(size: rep.size)
        img.addRepresentation(rep)
        return img
    }
}
