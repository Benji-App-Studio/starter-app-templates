import SwiftUI

/// "My Badges": every badge, in colour once earned.
struct BadgesCard: View {
    let earned: Set<String>

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Three across normally; at accessibility sizes two, so the names wrap instead of truncating.
    private var columns: [GridItem] {
        let count = typeSize.isAccessibilitySize ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top), count: count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text("My Badges").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(earned.count) of \(BadgesConfig.all.count)")
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
            }
            LazyVGrid(columns: columns, alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(BadgesConfig.all) { badge in
                    let isEarned = earned.contains(badge.id)
                    VStack(spacing: Theme.Spacing.xs) {
                        BadgeMedal(badge: badge, isEarned: isEarned)
                            .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                            .scaleEffect(isEarned ? 1 : 0.94)
                        Text(badge.title)
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(isEarned ? Theme.ink : Theme.muted)
                            .multilineTextAlignment(.center)
                            .lineLimit(typeSize.isAccessibilitySize ? 3 : 2, reservesSpace: true)
                            .minimumScaleFactor(0.85)
                    }
                    .frame(maxWidth: .infinity)
                    .animation(Motion.value, value: isEarned)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(badge.title)
                    .accessibilityValue(isEarned ? "Earned" : "Not earned yet: \(badge.detail)")
                }
            }
        }
        .card()
    }
}
