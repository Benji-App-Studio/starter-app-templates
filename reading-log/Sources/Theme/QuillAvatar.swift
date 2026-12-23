import SwiftUI

/// Quill's head and shoulders in a round frame: the speaker next to a question, a slide or a note.
struct QuillAvatar: View {
    var size: CGFloat = Theme.Size.avatar

    var body: some View {
        Image(MascotPose.avatar.assetName)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size, alignment: .top)
            .padding(.top, size * 0.08)
            .background(Theme.accentSoft)
            .clipShape(.circle)
            .accessibilityHidden(true)
    }
}
