import SwiftUI

/// A square instant print: the photo on cream paper with a wide foot and a caption written in it.
/// A drawn object of fixed size, so its caption does not follow Dynamic Type.
struct SnapPrint: View {
    let scene: String
    let recipe: EditRecipe
    var caption: String?
    let width: CGFloat

    @State private var source: SourceImage?

    var body: some View {
        let inset = (width * 0.06).rounded()
        VStack(spacing: 0) {
            RenderedPhoto(source: source, recipe: recipe, maxPixel: 600)
                .frame(width: width - inset * 2, height: width - inset * 2)
                .clipped()
            Text(caption ?? " ")
                .font(.system(size: width * 0.085, weight: .medium, design: .serif).italic())
                .foregroundStyle(Theme.Darkroom.paperInk)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, inset)
                .accessibilityHidden(caption == nil)
                .frame(maxWidth: .infinity)
                .frame(height: (width * 0.22).rounded())
        }
        .padding([.horizontal, .top], inset)
        .frame(width: width)
        .background(Theme.Darkroom.paper)
        .shadow(color: .black.opacity(0.3), radius: 10, y: 6)
        .accessibilityHidden(true)
        .task(id: scene) { source = SampleLibrary.source(scene) }
    }
}
