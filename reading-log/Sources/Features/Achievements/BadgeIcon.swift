import SwiftUI

/// A badge's round icon: gold when earned, a grey outline while locked.
struct BadgeIcon: View {
    let achievement: Achievement
    let isUnlocked: Bool
    var size: CGFloat = Theme.Size.badge

    var body: some View {
        Image(systemName: achievement.symbol)
            .font(.system(size: size * 0.42))
            .foregroundStyle(isUnlocked ? Theme.onGold : Theme.muted)
            .frame(width: size, height: size)
            .background(isUnlocked ? Theme.gold : Theme.well, in: .circle)
            .overlay {
                Circle().strokeBorder(isUnlocked ? Theme.goldSoft : Theme.hairline, lineWidth: Theme.Stroke.selected)
            }
            .accessibilityHidden(true)
    }
}
