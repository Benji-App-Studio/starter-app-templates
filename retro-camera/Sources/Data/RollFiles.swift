import Foundation

/// The app's own image files, in Application Support. Deleting here never touches the Photos
/// library: saving to Photos makes a separate copy there.
nonisolated enum RollFiles {
    static var directory: URL {
        URL.applicationSupportDirectory.appending(path: "Roll", directoryHint: .isDirectory)
    }

    static func full(_ id: UUID) -> URL { directory.appending(path: "\(id.uuidString).jpg") }
    static func original(_ id: UUID) -> URL { directory.appending(path: "\(id.uuidString)-original.jpg") }
    static func thumbnail(_ id: UUID) -> URL { directory.appending(path: "\(id.uuidString)-thumb.jpg") }

    @concurrent
    static func write(_ data: Data, to url: URL) async throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }

    @concurrent static func delete(_ id: UUID) async {
        for url in [full(id), original(id), thumbnail(id)] {
            try? FileManager.default.removeItem(at: url)
        }
    }

    /// Removes every stored print, original and thumbnail.
    static func deleteAll() {
        try? FileManager.default.removeItem(at: directory)
    }
}
