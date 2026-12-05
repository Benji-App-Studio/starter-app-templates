import SwiftUI

/// "My Badges": every badge, in colour once earned.
struct BadgesCard: View {
    let earned: Set<String>

    private let columns = [GridItem(.adaptive(minimum: 88), spacing: Theme.Spacing.sm, alignment: .top)]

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
                        Image(systemName: badge.symbol)
                            .font(.title)
                            .foregroundStyle(isEarned ? badge.tint.ink : Theme.muted.opacity(0.6))
                            .frame(width: Theme.Size.badge, height: Theme.Size.badge)
                            .background(isEarned ? badge.tint.color : Theme.well, in: .circle)
                            .overlay { Circle().strokeBorder(isEarned ? badge.tint.ink.opacity(0.5) : Theme.hairline, lineWidth: 2) }
                            .scaleEffect(isEarned ? 1 : 0.94)
                        Text(badge.title)
                            .font(Theme.Typeface.caption.weight(.medium))
                            .foregroundStyle(isEarned ? Theme.ink : Theme.muted)
                            .multilineTextAlignment(.center)
                            .lineLimit(2, reservesSpace: true)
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
