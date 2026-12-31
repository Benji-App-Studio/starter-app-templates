import Foundation

/// The walk that is running, kept as a file so it is not lost when iOS ends the app on the way.
nonisolated struct WalkDraft: Codable, Sendable {
    let startedAt: Date
    let savedAt: Date
    let meters: Double
    let route: [Double]

    private static var url: URL { URL.applicationSupportDirectory.appending(path: "walk.json") }

    func write() {
        try? FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
        try? JSONEncoder().encode(self).write(to: Self.url, options: .atomic)
    }

    /// The walk an earlier run of the app left behind, once.
    static func take() -> WalkDraft? {
        defer { remove() }
        return (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(WalkDraft.self, from: $0) }
    }

    static func remove() {
        try? FileManager.default.removeItem(at: url)
    }
}
