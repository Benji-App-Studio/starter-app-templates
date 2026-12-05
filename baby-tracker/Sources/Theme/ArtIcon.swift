import SwiftUI

/// One of the hand-drawn icons in the asset catalog, sized as a square.
struct ArtIcon: View {
    let name: String
    var size: CGFloat = Theme.Size.rowIcon

    var body: some View {
        Image(name)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
