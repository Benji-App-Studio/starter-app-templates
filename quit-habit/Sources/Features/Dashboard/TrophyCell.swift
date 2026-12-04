import SwiftUI

struct TrophyCell: View {
    let trophy: Trophy
    let date: Date?

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            TrophyBadge(art: trophy.art, isLocked: date == nil)
            Text(trophy.title)
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(date == nil ? Theme.secondary : Theme.ink)
                .multilineTextAlignment(.center)
            Text(date.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? "Not won yet")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
