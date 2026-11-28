import Cocoa

public enum TileTopologyManager {
    public static func alignDisplays(primaryID: CGDirectDisplayID, secondaryID: CGDirectDisplayID, orientation: TileSplitOrientation, width: UInt, height: UInt) {
        var config: CGDisplayConfigRef?
        guard CGBeginDisplayConfiguration(&config) == .success, let cfg = config else { return }
        let primaryBounds = CGDisplayBounds(primaryID)
        let mainID = CGMainDisplayID()
        let mainBounds = CGDisplayBounds(mainID)

        let primX = primaryBounds.origin.x != 0 ? Int32(primaryBounds.origin.x) : Int32(mainBounds.maxX)
        let primY = Int32(primaryBounds.origin.y)
        CGConfigureDisplayOrigin(cfg, primaryID, primX, primY)

        let secX = orientation == .vertical ? (primX + Int32(width)) : primX
        let secY = orientation == .vertical ? primY : (primY + Int32(height))
        CGConfigureDisplayOrigin(cfg, secondaryID, secX, secY)
        CGCompleteDisplayConfiguration(cfg, .permanently)
    }
}
