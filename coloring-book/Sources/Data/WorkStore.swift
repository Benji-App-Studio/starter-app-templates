import CoreGraphics
import Foundation
import UIKit

/// The pixels of saved works, on the device only. Each work has a folder named by its id in
/// Application Support/Works holding the paint layer, a thumbnail, and for imported pictures the
/// line work.
enum WorkStore {
    static let thumbnailPixels = 600

    private static let cache = NSCache<NSString, UIImage>()

    static var root: URL {
        URL.applicationSupportDirectory.appending(path: "Works", directoryHint: .isDirectory)
    }

    static func folder(for id: UUID) -> URL {
        root.appending(path: id.uuidString, directoryHint: .isDirectory)
    }

    static func save(id: UUID, paint: CGImage, ink: CGImage?, thumbnail: CGImage) throws {
        let folder = folder(for: id)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try ImageFiles.writePNG(paint, to: folder.appending(path: "paint.png"))
        if let ink {
            try ImageFiles.writePNG(ink, to: folder.appending(path: "ink.png"))
        }
        try ImageFiles.writeJPEG(thumbnail, to: folder.appending(path: "thumbnail.jpg"))
        cache.removeAllObjects()
    }

    static func paint(for id: UUID) -> CGImage? {
        ImageFiles.read(folder(for: id).appending(path: "paint.png"))
    }

    static func ink(for id: UUID) -> CGImage? {
        ImageFiles.read(folder(for: id).appending(path: "ink.png"))
    }

    /// The saved preview. `revision` keys the cache so a re-saved work shows its new picture.
    static func thumbnail(for id: UUID, revision: Int) -> UIImage? {
        let key = "\(id.uuidString)-\(revision)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let image = ImageFiles.read(folder(for: id).appending(path: "thumbnail.jpg")) else { return nil }
        let picture = UIImage(cgImage: image)
        cache.setObject(picture, forKey: key)
        return picture
    }

    static func delete(id: UUID) {
        try? FileManager.default.removeItem(at: folder(for: id))
    }

    static func deleteAll() {
        try? FileManager.default.removeItem(at: root)
        cache.removeAllObjects()
    }

    /// Writes a full-size PNG to the temporary folder for the share sheet or printing.
    static func exportFile(_ image: CGImage, named name: String) -> URL? {
        let safe = name.replacing("/", with: "-")
        let url = URL.temporaryDirectory.appending(path: "\(safe.isEmpty ? "Artwork" : safe).png")
        do {
            try ImageFiles.writePNG(image, to: url)
            return url
        } catch {
            return nil
        }
    }
}
