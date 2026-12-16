import SwiftUI

/// A sound's painted icon on its sand tile.
struct SoundIcon: View {
    let sound: Sound
    var size: CGFloat = Theme.Size.soundTile

    var body: some View {
        Image(decorative: sound.icon)
            .resizable()
            .scaledToFit()
            .padding(size * 0.12)
            .frame(width: size, height: size)
            .background(
                LinearGradient(colors: [Theme.tile, Theme.tileDeep], startPoint: .top, endPoint: .bottom),
                in: .rect(cornerRadius: size * 0.28)
            )
            // A thin light rim along the top, like a pressed biscuit.
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.28)
                    .strokeBorder(.white.opacity(0.35), lineWidth: Theme.Stroke.hairline)
            }
            .accessibilityHidden(true)
    }
}
