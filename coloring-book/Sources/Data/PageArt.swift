import CoreGraphics
import Foundation
import UIKit

/// The bundled line art. Pages are plain PNG files in the bundle (not asset catalog entries), so
/// the engine reads exactly the pixels that were checked for leaks.
enum PageArt {
    private static let cache = NSCache<NSString, UIImage>()

    static func url(for pageID: String) -> URL? {
        Bundle.main.url(forResource: pageID, withExtension: "png")
    }

    /// The full page for the canvas.
    static func image(for pageID: String) -> CGImage? {
        url(for: pageID).flatMap(ImageFiles.read)
    }

    /// A small copy for grids and cards.
    static func thumbnail(for pageID: String, maxPixels: Int = 480) -> UIImage? {
        let key = "\(pageID)-\(maxPixels)" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let url = url(for: pageID), let image = ImageFiles.thumbnail(url, maxPixels: maxPixels) else { return nil }
        let picture = UIImage(cgImage: image)
        cache.setObject(picture, forKey: key)
        return picture
    }
}
