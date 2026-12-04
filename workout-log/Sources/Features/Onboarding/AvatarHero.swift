import SwiftUI

/// A big avatar standing on soft rays.
struct AvatarHero: View {
    let avatar: Int

    var body: some View {
        ZStack {
            RayBurst()
            Image("avatar-\(avatar)")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.avatarHero, height: Theme.Size.avatarHero)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }
}
