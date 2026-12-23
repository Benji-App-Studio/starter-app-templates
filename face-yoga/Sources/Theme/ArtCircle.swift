import SwiftUI

/// A cutout illustration in a tinted circle: thumbnails for areas, goals, avatars and rows.
struct ArtCircle: View {
    let name: String
    var size: CGFloat = Theme.Size.thumb
    var tint: Tint = .peach

    var body: some View {
        Image(decorative: name)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .background(tint.color)
            .clipShape(.circle)
            .accessibilityHidden(true)
    }
}
