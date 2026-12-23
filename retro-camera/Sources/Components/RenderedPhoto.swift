import SwiftUI

/// Shows a source developed with a recipe, rendered off the main actor at a size that suits the
/// view. Re-renders when the recipe changes; the new picture crossfades in.
struct RenderedPhoto: View {
    let source: SourceImage?
    let recipe: EditRecipe
    var maxPixel: CGFloat = 900
    var contentMode: ContentMode = .fill
    /// When true the view takes the rendered print's own shape (a border changes it) and shows
    /// nothing until the first render, instead of a grey placeholder filling the frame.
    var takesPrintShape = false

    @State private var image: RenderedImage?

    var body: some View {
        ZStack {
            if !takesPrintShape { Theme.raised }
            if let image {
                Image(decorative: image.cgImage, scale: 1)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: image?.cgImage)
        .task(id: TaskKey(recipe: recipe, hasSource: source != nil)) {
            guard let source else { return }
            image = await FilmEngine.shared.render(source, recipe: recipe, maxPixel: maxPixel)
        }
    }

    private struct TaskKey: Equatable {
        let recipe: EditRecipe
        let hasSource: Bool
    }
}
