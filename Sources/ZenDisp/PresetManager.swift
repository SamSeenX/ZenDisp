import Foundation

private func gcd(_ a: UInt, _ b: UInt) -> UInt {
    b == 0 ? a : gcd(b, a % b)
}

public struct DisplayPreset: Codable, Equatable {
    public let id: String
    public let width: UInt
    public let height: UInt
    public let refreshRate: Double
    public let name: String
    public let isCustom: Bool
    public let scaleFactor: UInt
    
    public var isHiDPI: Bool { scaleFactor > 1 }
    
    public init(width: UInt, height: UInt, refreshRate: Double = 60.0, name: String, isCustom: Bool = false, scaleFactor: UInt = 2) {
        self.id = "\(width)x\(height)@\(Int(refreshRate))"
        self.width = width
        self.height = height
        self.refreshRate = refreshRate
        self.name = name
        self.isCustom = isCustom
        self.scaleFactor = scaleFactor
    }
    
    public func withScale(_ scale: UInt) -> DisplayPreset {
        return DisplayPreset(width: width, height: height, refreshRate: refreshRate, name: name, isCustom: isCustom, scaleFactor: scale)
    }
    
    public var scaleLabel: String {
        switch scaleFactor {
        case 1: return "1x"
        case 2: return "2x HiDPI"
        case 3: return "3x Ultra"
        default: return "\(scaleFactor)x"
        }
    }
    
    public var aspectLabel: String {
        let g = gcd(width, height)
        let rw = width / g, rh = height / g
        if rw == 8 && rh == 5 { return "16:10 • \(scaleLabel)" }
        return height > width ? "\(rw):\(rh) Portrait • \(scaleLabel)" : "\(rw):\(rh) • \(scaleLabel)"
    }
    
    public static let default1080p = DisplayPreset(width: 1920, height: 1080, name: "1080p (1920×1080 16:9)")
    public static let default1440p = DisplayPreset(width: 2560, height: 1440, name: "2K (2560×1440 16:9)")
    public static let defaults: [DisplayPreset] = [.default1080p, .default1440p]
}

public struct SplitTemplate: Codable, Equatable {
    public let id: String
    public let name: String
    public let orientation: String
    public let ratio: Double
    public let subtitle: String

    public init(id: String = UUID().uuidString, name: String, orientation: String = "vertical", ratio: Double = 0.50, subtitle: String = "") {
        self.id = id
        self.name = name
        self.orientation = orientation
        self.ratio = ratio
        self.subtitle = subtitle
    }

    public static let defaults: [SplitTemplate] = [
        SplitTemplate(id: "dual_50", name: "Side-by-Side Dual (1:1)", orientation: "vertical", ratio: 0.50, subtitle: "2 Screens • 50/50 Split"),
        SplitTemplate(id: "sidebar_70_30", name: "Main & Sidebar (70:30)", orientation: "vertical", ratio: 0.70, subtitle: "YouTube / Main + Side Code"),
        SplitTemplate(id: "stacked_dual", name: "Top & Bottom Stacked", orientation: "horizontal", ratio: 0.50, subtitle: "2 Screens • Horizontal Split")
    ]
}

public final class PresetManager {
    public static let shared = PresetManager()
    public static let didChangeNotification = Notification.Name("ZenDisp_PresetsDidChange")
    private let customPresetsKey = "ZenDisp_CustomPresets"
    private let splitTemplatesKey = "ZenDisp_SplitTemplates_v1"
    private let scaleOverridesKey = "ZenDisp_ScaleOverrides_v1"

    public private(set) var customPresets: [DisplayPreset] = []
    public private(set) var splitTemplates: [SplitTemplate] = []
    private var scaleOverrides: [String: UInt] = [:]

    private init() { loadData() }

    public var allPresets: [DisplayPreset] {
        let list = DisplayPreset.defaults + customPresets
        return list.map { p in p.withScale(scaleOverrides[p.id] ?? p.scaleFactor) }
    }

    public func setScale(_ scale: UInt, for presetID: String) {
        scaleOverrides[presetID] = max(1, min(scale, 3))
        UserDefaults.standard.set(scaleOverrides, forKey: scaleOverridesKey)
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
    }

    public func scale(for presetID: String) -> UInt { scaleOverrides[presetID] ?? 2 }

    public func addCustomPreset(width: UInt, height: UInt, name: String, scaleFactor: UInt = 2) -> DisplayPreset {
        let preset = DisplayPreset(width: width, height: height, name: name, isCustom: true, scaleFactor: scaleFactor)
        customPresets.removeAll { $0.width == width && $0.height == height }
        customPresets.append(preset)
        scaleOverrides[preset.id] = scaleFactor
        saveCustomPresets()
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
        return preset
    }

    public func removeCustomPreset(id: String) {
        customPresets.removeAll { $0.id == id }
        scaleOverrides.removeValue(forKey: id)
        saveCustomPresets()
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
    }

    public func addSplitTemplate(name: String, orientation: String = "vertical", ratio: Double = 0.50) {
        let sub = "\(Int(ratio * 100))/\(Int((1 - ratio) * 100)) Split"
        splitTemplates.append(SplitTemplate(name: name, orientation: orientation, ratio: ratio, subtitle: sub))
        saveSplitTemplates()
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
    }

    public func removeSplitTemplate(id: String) {
        splitTemplates.removeAll { $0.id == id }
        saveSplitTemplates()
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
    }

    @discardableResult
    public func saveCurrentSplitTemplate(name: String) -> SplitTemplate? {
        guard let tc = StreamWindowManager.shared.tiledController else { return nil }
        let orient = tc.rootNode.splitOrientation == .horizontal ? "horizontal" : "vertical"
        let ratio = Double(tc.rootNode.splitRatio)
        let template = SplitTemplate(name: name, orientation: orient, ratio: ratio, subtitle: "\(Int(ratio * 100))/\(Int((1 - ratio) * 100)) Split")
        splitTemplates.append(template)
        saveSplitTemplates()
        NotificationCenter.default.post(name: PresetManager.didChangeNotification, object: nil)
        return template
    }

    public func launchSplitTemplate(_ template: SplitTemplate) {
        VirtualDisplayManager.shared.teardownAllDisplays()
        guard let rootID = VirtualDisplayManager.shared.createSilentDisplay(preset: .default1080p) else { return }
        let tc = TiledWindowController(initialDisplayID: rootID, preset: .default1080p)
        StreamWindowManager.shared.setTiledController(tc)
        let orient: TileSplitOrientation = template.orientation == "horizontal" ? .horizontal : .vertical
        _ = tc.splitTile(orientation: orient, ratio: CGFloat(template.ratio))
    }

    private func loadData() {
        if let dict = UserDefaults.standard.dictionary(forKey: scaleOverridesKey) as? [String: Int] {
            scaleOverrides = dict.mapValues { UInt($0) }
        }
        if let data = UserDefaults.standard.data(forKey: customPresetsKey),
           let decoded = try? JSONDecoder().decode([DisplayPreset].self, from: data) { customPresets = decoded }
        if let data = UserDefaults.standard.data(forKey: splitTemplatesKey),
           let decoded = try? JSONDecoder().decode([SplitTemplate].self, from: data), !decoded.isEmpty {
            splitTemplates = decoded
        } else {
            splitTemplates = SplitTemplate.defaults
            saveSplitTemplates()
        }
    }

    private func saveCustomPresets() {
        if let enc = try? JSONEncoder().encode(customPresets) { UserDefaults.standard.set(enc, forKey: customPresetsKey) }
    }

    private func saveSplitTemplates() {
        if let enc = try? JSONEncoder().encode(splitTemplates) { UserDefaults.standard.set(enc, forKey: splitTemplatesKey) }
    }
}
