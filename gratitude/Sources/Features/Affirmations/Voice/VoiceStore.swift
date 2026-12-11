import Foundation

/// The person's own affirmation recordings, kept in Application Support and never uploaded.
enum VoiceStore {
    static var folder: URL {
        let url = URL.applicationSupportDirectory.appending(path: "Voices", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func url(_ name: String) -> URL {
        folder.appending(path: name)
    }

    static func exists(_ name: String?) -> Bool {
        guard let name else { return false }
        return FileManager.default.fileExists(atPath: url(name).path())
    }

    static func delete(_ name: String?) {
        guard let name else { return }
        try? FileManager.default.removeItem(at: url(name))
    }

    /// Used by Delete all data.
    static func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
    }
}
