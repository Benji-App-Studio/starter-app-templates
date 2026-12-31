import UIKit

/// Reads stored images off the main actor.
enum ImageFiles {
    /// Thumbnails already read, so a cell that scrolls back shows its picture at once.
    static let thumbnails = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 120
        return cache
    }()

    @concurrent
    static func load(_ url: URL) async -> UIImage? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    @concurrent
    static func data(_ url: URL) async -> Data? {
        try? Data(contentsOf: url)
    }
}
