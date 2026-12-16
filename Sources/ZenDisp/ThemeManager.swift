import Cocoa

public enum AppThemeMode: String, CaseIterable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    public var title: String {
        switch self {
        case .system: return "Auto (System)"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

public final class ThemeManager {
    public static let shared = ThemeManager()
    public static let didChangeNotification = Notification.Name("ZenDispThemeDidChange")
    private let themeKey = "zendisp_theme_mode"

    public var currentMode: AppThemeMode {
        get {
            guard let raw = UserDefaults.standard.string(forKey: themeKey),
                  let mode = AppThemeMode(rawValue: raw) else {
                return .system
            }
            return mode
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: themeKey)
            applyTheme()
        }
    }

    public func applyTheme() {
        switch currentMode {
        case .system:
            NSApp.appearance = nil
        case .light:
            NSApp.appearance = NSAppearance(named: .aqua)
        case .dark:
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
        NotificationCenter.default.post(name: ThemeManager.didChangeNotification, object: nil)
    }

    public static var labelColor: NSColor {
        .labelColor
    }

    public static var secondaryLabelColor: NSColor {
        .secondaryLabelColor
    }

    public static var cardBackground: NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(white: 0.16, alpha: 0.92)
                : NSColor(white: 0.95, alpha: 0.92)
        }
    }

    public static var cardBorder: NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(white: 0.32, alpha: 0.65)
                : NSColor(white: 0.78, alpha: 0.75)
        }
    }

    public static var accentColor: NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(red: 0.08, green: 0.72, blue: 0.65, alpha: 1.0)
                : NSColor(red: 0.06, green: 0.58, blue: 0.53, alpha: 1.0)
        }
    }

    public static var headerBlue: NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(red: 0.44, green: 0.78, blue: 1.0, alpha: 1.0)
                : NSColor(red: 0.08, green: 0.44, blue: 0.76, alpha: 1.0)
        }
    }

    public static var warningAmber: NSColor {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(red: 0.98, green: 0.65, blue: 0.12, alpha: 1.0)
                : NSColor(red: 0.85, green: 0.45, blue: 0.05, alpha: 1.0)
        }
    }
}
