import Foundation
import Photos

/// Adds a finished picture to the photo library. Asks for add-only access the first time.
/// Nonisolated on purpose: Photos runs the change block on its own queue, so the block must not
/// belong to the main actor.
nonisolated enum PhotoSaver {
    enum Outcome: Sendable {
        case saved, denied, failed
    }

    static func save(fileAt url: URL) async -> Outcome {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return .denied }
        do {
            try await PHPhotoLibrary.shared().performChanges { @Sendable in
                PHAssetCreationRequest.forAsset().addResource(with: .photo, fileURL: url, options: nil)
            }
            return .saved
        } catch {
            return .failed
        }
    }
}
