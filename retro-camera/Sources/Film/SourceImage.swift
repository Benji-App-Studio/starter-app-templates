import CoreImage
import Foundation

/// An original photo ready for the engine. `CIImage` is an immutable recipe, safe to share
/// between the main actor and the engine.
nonisolated struct SourceImage: @unchecked Sendable {
    let ciImage: CIImage

    /// Decodes JPEG, HEIC or PNG bytes and applies the EXIF orientation.
    init?(data: Data) {
        guard let image = CIImage(data: data, options: [.applyOrientationProperty: true]) else { return nil }
        ciImage = image
    }

    init(ciImage: CIImage) {
        self.ciImage = ciImage
    }
}
