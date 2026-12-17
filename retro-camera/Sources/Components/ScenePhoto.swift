import SwiftUI

/// One of our tall scene photos (Sume), developed with a recipe and filling whatever frame it is
/// given. Used full-bleed in onboarding and inside the viewfinder and banner art.
struct ScenePhoto: View {
    let name: String
    let recipe: EditRecipe
    var maxPixel: CGFloat = 1400

    @State private var source: SourceImage?

    var body: some View {
        Color.clear
            .overlay {
                RenderedPhoto(source: source, recipe: recipe, maxPixel: maxPixel, contentMode: .fill, takesPrintShape: true)
            }
            .clipped()
            .accessibilityHidden(true)
            .task(id: name) { source = SampleLibrary.source(name) }
    }
}
