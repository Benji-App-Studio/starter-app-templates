import SwiftUI

/// One of our photos in one look, filling whatever frame it is given.
struct ScenePhoto: View {
    private let picture: SamplePicture
    private let alignment: Alignment
    @State private var image: RenderedImage?

    /// - Parameter alignment: the part of the photo that stays in view when the frame is wider than the photo.
    init(name: String, recipe: EditRecipe, maxPixel: CGFloat = 1400, alignment: Alignment = .center) {
        self.init(SamplePicture(name: name, recipe: recipe, maxPixel: maxPixel), alignment: alignment)
    }

    init(_ picture: SamplePicture, alignment: Alignment = .center) {
        self.picture = picture
        self.alignment = alignment
        _image = State(initialValue: picture.ready)
    }

    var body: some View {
        Color.clear
            .overlay(alignment: alignment) {
                if let image {
                    Image(decorative: image.cgImage, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
            .clipped()
            // Clipping hides the overflow but still lets it take touches from what lies below.
            .allowsHitTesting(false)
            .animation(Motion.appear, value: image == nil)
            .accessibilityHidden(true)
            .task(id: picture) { image = await picture.make() }
    }
}
