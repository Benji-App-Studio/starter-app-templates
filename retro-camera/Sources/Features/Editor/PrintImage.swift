import SwiftUI

/// A rendered print fitted on the darkroom background. The background hides the picture under it
/// when two prints of different shapes slide over each other.
struct PrintImage: View {
    let image: RenderedImage

    var body: some View {
        Theme.Darkroom.background
            .overlay {
                Image(decorative: image.cgImage, scale: 1)
                    .resizable()
                    .scaledToFit()
                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
            }
    }
}
