import SwiftUI

/// Noa's face in a plum circle, beside her chat messages and in the player.
struct CoachAvatar: View {
    var size: CGFloat = Theme.Size.chatAvatar

    var body: some View {
        Image(decorative: "noa-avatar")
            .resizable()
            .scaledToFit()
            .padding(size * 0.06)
            .frame(width: size, height: size)
            .background(Theme.accentSoft, in: .circle)
            .clipShape(.circle)
            .accessibilityHidden(true)
    }
}
