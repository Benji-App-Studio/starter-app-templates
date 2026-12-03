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
            .background(Theme.tile, in: .rect(cornerRadius: size * 0.25))
            .accessibilityHidden(true)
    }
}
