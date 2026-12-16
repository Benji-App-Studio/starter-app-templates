import SwiftUI

/// A badge: its illustrated medallion (from Sume, named `badge-<id>`), in full colour when earned
/// and faded to grey while locked.
struct BadgeIcon: View {
    let achievement: Achievement
    let isUnlocked: Bool
    var size: CGFloat = Theme.Size.badge

    var body: some View {
        Image(decorative: "badge-\(achievement.id)")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .grayscale(isUnlocked ? 0 : 1)
            .opacity(isUnlocked ? 1 : 0.35)
            .accessibilityHidden(true)
    }
}
