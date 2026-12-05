import Foundation

/// The dog's photo as one JPEG in Application Support. Read once at launch, written on change.
enum AvatarFile {
    private static var url: URL {
        URL.applicationSupportDirectory.appending(path: "avatar.jpg")
    }

    static func read() -> Data? {
        try? Data(contentsOf: url)
    }

    static func write(_ data: Data?) {
        guard let data else {
            try? FileManager.default.removeItem(at: url)
            return
        }
        try? FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        try? data.write(to: url, options: .atomic)
    }
}
