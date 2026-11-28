import Cocoa

public struct TileKeybindSettings {
    public static let didChangeNotification = Notification.Name("ZenDispTileKeybindsChanged")
    
    // UserDefaults keys
    private static let kSplitVerticalKey = "ZenDisp_Keybind_SplitVertical"
    private static let kSplitHorizontalKey = "ZenDisp_Keybind_SplitHorizontal"
    private static let kCloseTileKey = "ZenDisp_Keybind_CloseTile"
    
    // Key codes: 9 = V, 4 = H, 51 = Delete / Backspace
    public static var splitVerticalKeyCode: UInt16 {
        get { ((UserDefaults.standard.object(forKey: kSplitVerticalKey) as? Int).map { UInt16($0) }) ?? 9 }
        set {
            UserDefaults.standard.set(Int(newValue), forKey: kSplitVerticalKey)
            NotificationCenter.default.post(name: didChangeNotification, object: nil)
        }
    }
    
    public static var splitHorizontalKeyCode: UInt16 {
        get { ((UserDefaults.standard.object(forKey: kSplitHorizontalKey) as? Int).map { UInt16($0) }) ?? 4 }
        set {
            UserDefaults.standard.set(Int(newValue), forKey: kSplitHorizontalKey)
            NotificationCenter.default.post(name: didChangeNotification, object: nil)
        }
    }
    
    public static var closeTileKeyCode: UInt16 {
        get { ((UserDefaults.standard.object(forKey: kCloseTileKey) as? Int).map { UInt16($0) }) ?? 51 }
        set {
            UserDefaults.standard.set(Int(newValue), forKey: kCloseTileKey)
            NotificationCenter.default.post(name: didChangeNotification, object: nil)
        }
    }
    
    public static var splitVerticalLabel: String { "⌃ ⌥ V" }
    public static var splitHorizontalLabel: String { "⌃ ⌥ H" }
    public static var closeTileLabel: String { "⌃ ⌥ ⌫" }
}
