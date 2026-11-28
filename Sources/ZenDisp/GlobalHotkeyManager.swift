import Cocoa
import Carbon

public final class GlobalHotkeyManager {
    public static let shared = GlobalHotkeyManager()
    private var hotKeyRefs: [EventHotKeyRef] = []
    private var handlerUPP: EventHandlerUPP?
    
    private init() {}
    
    public func start() {
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let upp: EventHandlerUPP = { (_, event, _) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            let err = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
            if err == noErr {
                GlobalHotkeyManager.shared.handleHotKey(id: hotKeyID.id)
                return noErr
            }
            return noErr
        }
        self.handlerUPP = upp
        InstallEventHandler(GetEventDispatcherTarget(), upp, 1, &eventType, nil, nil)
        registerHotkeys()
    }
    
    private func registerHotkeys() {
        // IDs: 1: Panic, 2: Release Cursor, 3: Dismiss HUD, 4: Warp Center, 5: Split Vert, 6: Split Horiz, 7: Close Tile
        register(id: 1, key: UInt32(kVK_ANSI_R), mods: UInt32(optionKey | cmdKey | controlKey))
        register(id: 2, key: UInt32(kVK_Escape), mods: UInt32(controlKey))
        register(id: 3, key: UInt32(kVK_ANSI_D), mods: UInt32(optionKey))
        register(id: 4, key: UInt32(kVK_ANSI_W), mods: UInt32(controlKey | optionKey))
        register(id: 5, key: UInt32(kVK_ANSI_V), mods: UInt32(controlKey | optionKey))
        register(id: 6, key: UInt32(kVK_ANSI_H), mods: UInt32(controlKey | optionKey))
        register(id: 7, key: UInt32(kVK_Delete), mods: UInt32(controlKey | optionKey))
        
        // Warp 1..9: Control + Option + 1..9 (IDs 101..109)
        let numKeys: [Int] = [kVK_ANSI_1, kVK_ANSI_2, kVK_ANSI_3, kVK_ANSI_4, kVK_ANSI_5, kVK_ANSI_6, kVK_ANSI_7, kVK_ANSI_8, kVK_ANSI_9]
        for (idx, key) in numKeys.enumerated() {
            register(id: UInt32(101 + idx), key: UInt32(key), mods: UInt32(controlKey | optionKey))
        }
    }
    
    private func register(id: UInt32, key: UInt32, mods: UInt32) {
        var hotKeyRef: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: 0x5a44484b, id: id)
        RegisterEventHotKey(key, mods, hotKeyID, GetEventDispatcherTarget(), 0, &hotKeyRef)
        if let ref = hotKeyRef {
            hotKeyRefs.append(ref)
        }
    }
    
    private func handleHotKey(id: UInt32) {
        DispatchQueue.main.async {
            switch id {
            case 1: MenuBarController.shared.panicReset()
            case 2: CursorRouter.shared.releaseToHost()
            case 3: StreamWindowManager.shared.dismissAllHUDs()
            case 4:
                if let firstID = VirtualDisplayManager.shared.activeDisplayIDs.first {
                    CursorRouter.shared.warpToCenter(of: firstID)
                }
            case 5:
                _ = StreamWindowManager.shared.splitActiveTiledScreen(orientation: .vertical)
            case 6:
                _ = StreamWindowManager.shared.splitActiveTiledScreen(orientation: .horizontal)
            case 7:
                StreamWindowManager.shared.closeActiveTile()
            case 101...109:
                let idx = Int(id - 101)
                let ids = VirtualDisplayManager.shared.activeDisplayIDs
                if idx < ids.count { CursorRouter.shared.warpToCenter(of: ids[idx]) }
            default: break
            }
        }
    }
}
