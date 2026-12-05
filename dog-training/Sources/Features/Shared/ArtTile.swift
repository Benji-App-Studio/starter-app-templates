import SwiftUI

/// Biscuit on a coloured rounded square: course and command cards, lesson rows, articles.
struct ArtTile: View {
    let pose: MascotPose
    var fill: Color = Theme.accentSoft
    var size: CGFloat = Theme.Size.thumb

    var body: some View {
        Mascot(pose: pose, size: size * 0.86)
            .frame(width: size, height: size)
            .background(fill, in: .rect(cornerRadius: size * 0.28))
    }
}
