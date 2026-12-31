import Foundation

/// One of our own photos in one look and size. Finished pictures are kept, so a page that was
/// prepared one step ahead is right from its first frame.
struct SamplePicture: Hashable {
    let name: String
    let recipe: EditRecipe
    let maxPixel: CGFloat

    /// The picture, when it has been made before.
    var ready: RenderedImage? {
        Self.finished.object(forKey: key)?.image
    }

    /// Makes the picture, or returns the finished one.
    func make() async -> RenderedImage? {
        if let ready { return ready }
        guard let source = SampleLibrary.source(name),
              let image = await FilmEngine.shared.render(source, recipe: recipe, maxPixel: maxPixel) else { return nil }
        Self.finished.setObject(Entry(image: image), forKey: key, cost: image.cgImage.bytesPerRow * image.cgImage.height)
        return image
    }

    /// Makes pictures for a screen that comes next.
    static func prepare(_ pictures: [SamplePicture]) async {
        for picture in pictures where !Task.isCancelled {
            _ = await picture.make()
        }
    }

    private var key: NSString { "\(name) \(recipe.hashValue) \(maxPixel)" as NSString }

    private static let finished = {
        let cache = NSCache<NSString, Entry>()
        cache.totalCostLimit = 120_000_000
        return cache
    }()

    private final class Entry {
        let image: RenderedImage
        init(image: RenderedImage) { self.image = image }
    }
}
