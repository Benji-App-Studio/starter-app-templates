import Photos

/// Saves a copy to the Photos library with add-only access: the app can add photos but never read
/// or delete anything there.
enum PhotoLibrarySaver {
    enum Failure: Error {
        case denied
        case failed
    }

    static func save(_ jpeg: Data) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw Failure.denied }
        do {
            try await PHPhotoLibrary.shared().performChanges(addRequest(for: jpeg))
        } catch {
            throw Failure.failed
        }
    }

    /// Photos runs the change block on its own queue. Built here, outside the main actor, so the
    /// block is not main-actor isolated (that traps at runtime on Photos' queue).
    nonisolated private static func addRequest(for jpeg: Data) -> @Sendable () -> Void {
        {
            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: jpeg, options: nil)
        }
    }
}
