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
    /// The preview in the film before this one, for the slide from one to the other.
    private(set) var previousPreview: RenderedImage?
    /// Counts the changes of film that have reached the preview.
    private(set) var filmChanges = 0
    /// The photo without film, light or adjustments, in the crop and border of the recipe.
    private(set) var original: RenderedImage?
    /// The photo in every film, small, for the film strip.
    private(set) var filmThumbs: [String: RenderedImage] = [:]
    /// The photo small and square, for thumbs of mixes.
    private(set) var thumbSource: SourceImage?

    private var renderTask: Task<Void, Never>?
    private var previewFilm: String
    private var originalRecipe: EditRecipe?
    static let previewPixels: CGFloat = 1400

    init(source: SourceImage, recipe: EditRecipe) {
        self.source = source
        self.recipe = recipe
        previewFilm = recipe.presetID
    }

    func start() async {
        let engine = FilmEngine.shared
        preview = await engine.render(source, recipe: recipe, maxPixel: Self.previewPixels)
        await renderOriginal()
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
            if recipe.presetID != previewFilm {
                previewFilm = recipe.presetID
                previousPreview = preview
                filmChanges += 1
            }
            preview = image
            await renderOriginal()
        }
    }

    /// Again only when the crop or the border has changed.
    private func renderOriginal() async {
        let plain = EditRecipe(presetID: FilmCatalog.original.id, frame: recipe.frame, crop: recipe.crop)
        guard plain != originalRecipe else { return }
        guard let image = await FilmEngine.shared.render(source, recipe: plain, maxPixel: Self.previewPixels),
              !Task.isCancelled else { return }
        originalRecipe = plain
        original = image
    }
}
