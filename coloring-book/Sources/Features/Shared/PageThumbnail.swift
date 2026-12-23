import SwiftUI

/// A page's line art on white paper, square, for grids and cards.
struct PageThumbnail: View {
    let pageID: String
    var maxPixels = 480

    var body: some View {
        Theme.paper
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                if let picture = PageArt.thumbnail(for: pageID, maxPixels: maxPixels) {
                    Image(uiImage: picture)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .padding(Theme.Spacing.xs)
                }
            }
            .accessibilityHidden(true)
    }
}
