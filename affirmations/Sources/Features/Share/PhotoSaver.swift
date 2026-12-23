import Photos
import UIKit

/// Adds an image to the photo library. Needs add-only access, asked for by the share screen.
enum PhotoSaver {
    nonisolated static func save(_ image: UIImage) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
    }
}
