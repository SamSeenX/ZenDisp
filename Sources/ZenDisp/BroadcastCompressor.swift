import Cocoa
import CoreMedia
import ImageIO

public final class BroadcastCompressor {
    public static let shared = BroadcastCompressor()
    private let context = CIContext()
    
    private init() {}
    
    public func compressToJPEG(_ buffer: CVImageBuffer, quality: Float = 0.70) -> Data? {
        let ci = CIImage(cvImageBuffer: buffer)
        guard let cg = context.createCGImage(ci, from: ci.extent) else { return nil }
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil) else { return nil }
        let opts: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(dest, cg, opts as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }
}
