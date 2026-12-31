import SwiftUI

/// Shows a source developed with a recipe, rendered off the main actor at a size that suits the
/// view. Re-renders when the recipe changes; the new picture replaces it.
struct RenderedPhoto: View {
    let source: SourceImage?
    let recipe: EditRecipe
    var maxPixel: CGFloat = 900

    @State private var image: RenderedImage?

    var body: some View {
        // The colour takes the size it is offered; a photo of another shape cannot push the frame wider.
        Theme.raised
            .overlay {
                if let image {
                    Image(decorative: image.cgImage, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
            .clipped()
            .contentShape(.rect)
        .animation(Motion.appear, value: image == nil)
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
