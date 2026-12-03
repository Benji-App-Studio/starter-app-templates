import SwiftUI

/// Dozy in a circle, top right on Home and Library: opens Profile.
struct AvatarButton: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Button {
            model.presentsProfile = true
        } label: {
            Image(decorative: "dozy-welcome")
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xxs)
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .background(Theme.tile, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Profile and settings")
    }
}
