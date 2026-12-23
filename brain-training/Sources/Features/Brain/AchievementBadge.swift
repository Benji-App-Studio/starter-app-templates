import SwiftUI

/// A badge in the grid: coloured when earned, a grey outline when not.
struct AchievementBadge: View {
    let achievement: Achievement
    let isUnlocked: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

    /// A tile with the title under the circle; a row at accessibility sizes, where the grid has one column.
    private var badgeLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
            : AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
    }

    var body: some View {
        badgeLayout {
            Image(systemName: isUnlocked ? achievement.symbol : "lock.fill")
                .font(.title3.weight(.semibold))
                .foregroundStyle(isUnlocked ? .white : Theme.muted)
                .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                .background(isUnlocked ? achievement.color : Theme.well, in: .circle)
            Text(achievement.title)
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(isUnlocked ? Theme.ink : Theme.muted)
                .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .center)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isUnlocked ? "Earned" : "Not earned yet")
    }
}
