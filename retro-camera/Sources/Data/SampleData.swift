#if DEBUG
import SwiftData
import SwiftUI

/// Fills the roll with our own sample photos, a collage and two mixes, so every screen can be
/// seen with content. Development builds only.
enum SampleData {
    private static let photos: [(String, EditRecipe, Bool)] = [
        ("sample-car", EditRecipe(presetID: "honey200", light: .leak, lightAmount: 0.5), true),
        ("sample-tram", EditRecipe(presetID: "nightbus800", light: .flare), false),
        ("sample-window", EditRecipe(presetID: "ash400", crop: .square), false),
        ("sample-seaside", EditRecipe(presetID: "tidewater400", frame: .border), true),
        ("sample-dog", EditRecipe(presetID: "milkglass", frame: .instant, crop: .square), false),
        ("sample-flowers", EditRecipe(presetID: "peach160", crop: .fourFive), false),
        ("sample-rooftop", EditRecipe(presetID: "faded98", light: .dust, lightAmount: 0.7), false),
        ("sample-beach", EditRecipe(presetID: "pocketflash", frame: .strip), false),
    ]

    static func load(into context: ModelContext) async throws {
        var stamp = Date.now.addingTimeInterval(-Double(photos.count + 2) * 3600 * 7)
        for (name, recipe, loved) in photos {
            guard let source = SampleLibrary.source(name) else { continue }
            let item = try await Darkroom.develop(source, recipe: recipe, in: context)
            item.createdAt = stamp
            item.isFavorite = loved
            stamp = stamp.addingTimeInterval(3600 * 7)
        }
        if let collage = await collageJPEG() {
            let item = try await Darkroom.fileCollage(collage, in: context)
            item.createdAt = stamp
        }
        context.insert(Mix(name: "Golden hour", recipe: EditRecipe(presetID: "honey200", intensity: 0.8, light: .leak, frame: .border)))
        context.insert(Mix(name: "Grandad's box", recipe: EditRecipe(presetID: "sepiapost", light: .scratches, crop: .square)))
        try context.save()
    }

    private static func collageJPEG() async -> Data? {
        var images: [Int: UIImage] = [:]
        for (index, name) in ["sample-beach", "sample-seaside", "sample-flowers"].enumerated() {
            guard let source = SampleLibrary.source(name),
                  let image = await FilmEngine.shared.render(source, recipe: EditRecipe(presetID: "peach160"), maxPixel: 1200)
            else { continue }
            images[index] = UIImage(cgImage: image.cgImage)
        }
        let width: CGFloat = 1600
        let renderer = ImageRenderer(content: CollageCanvas(
            layout: .trio, images: images, paper: .cream, caption: "By the sea",
            size: CGSize(width: width, height: width / CollageLayout.aspect)
        ))
        renderer.scale = 1
        return renderer.uiImage?.jpegData(compressionQuality: 0.9)
    }
}
#endif
