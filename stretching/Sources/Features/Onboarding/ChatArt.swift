import SwiftUI

/// One of Noa's illustrations sent as a picture in the chat, lined up with her bubbles.
struct ChatArt: View {
    let art: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize {
            PoseArt(art: art, radius: Theme.Radius.bubble, padding: Theme.Spacing.md)
                .frame(height: 220)
                .padding(.leading, Theme.Size.chatAvatar + Theme.Spacing.sm)
                .padding(.trailing, Theme.Spacing.xl)
                .padding(.vertical, Theme.Spacing.xxs)
        }
    }
}
