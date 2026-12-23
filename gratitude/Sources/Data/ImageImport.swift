import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Photos are shrunk on import so the database and the device stay light.
enum ImageImport {
    nonisolated static let maxPixel: CGFloat = 1600

    /// A JPEG no larger than `maxPixel` on its long side, or nil when the data is not an image.
    @concurrent
    nonisolated static func downsample(_ data: Data, maxPixel: CGFloat = maxPixel) async -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.82] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }
}
