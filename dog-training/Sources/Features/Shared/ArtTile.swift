import SwiftUI

/// Biscuit in a small rounded window: rows of articles, lessons, search results.
struct ArtTile: View {
    let pose: MascotPose
    var tint: TileTint = .peach
    var size: CGFloat = Theme.Size.thumb

    var body: some View {
        ArtWindow(pose: pose, tint: tint, size: size * 0.86, floor: 0.86)
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * 0.26))
    }
}
