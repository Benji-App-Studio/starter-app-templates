import CoreImage
import Observation
import SwiftUI

/// The editor's working state. Every recipe change renders a new preview off the main actor; a
/// newer change cancels a render still waiting, so dragging a slider never queues up work.
@Observable
final class EditorModel {
    let source: SourceImage
    var recipe: EditRecipe {
        didSet { if recipe != oldValue { schedulePreview() } }
    }
    private(set) var preview: RenderedImage?
    private(set) var original: RenderedImage?
    /// The photo in every film, small, for the film strip.
    private(set) var filmThumbs: [String: RenderedImage] = [:]
    /// The photo small and square, for thumbs of mixes.
    private(set) var thumbSource: SourceImage?

    private var renderTask: Task<Void, Never>?
    static let previewPixels: CGFloat = 1400

    init(source: SourceImage, recipe: EditRecipe) {
        self.source = source
        self.recipe = recipe
    }

    func start() async {
        let engine = FilmEngine.shared
        preview = await engine.render(source, recipe: recipe, maxPixel: Self.previewPixels)
        original = await engine.render(source, recipe: .original, maxPixel: Self.previewPixels)
        guard let small = await engine.render(source, recipe: EditRecipe(presetID: "original", crop: .square), maxPixel: 200) else {
            return
        }
        let thumbSource = SourceImage(ciImage: CIImage(cgImage: small.cgImage))
        self.thumbSource = thumbSource
        for preset in FilmCatalog.withOriginal {
            filmThumbs[preset.id] = await engine.render(thumbSource, recipe: EditRecipe(presetID: preset.id), maxPixel: 200)
        }
    }

    private func schedulePreview() {
        renderTask?.cancel()
        let recipe = recipe
        let source = source
        renderTask = Task {
            try? await Task.sleep(for: .milliseconds(24))
            guard !Task.isCancelled else { return }
            let image = await FilmEngine.shared.render(source, recipe: recipe, maxPixel: Self.previewPixels)
            guard !Task.isCancelled else { return }
            preview = image
        }
    }
}
