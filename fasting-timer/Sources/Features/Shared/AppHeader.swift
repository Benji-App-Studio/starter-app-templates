import SwiftUI

/// The row at the top of Today and Fast: stars, the streak flame and total hours fasted.
struct AppHeader: View {
    let achievements: Achievements
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Theme.Spacing.md) {
                item("star.fill", Theme.star, "\(achievements.stars)", "stars")
                item("flame.fill", Theme.apricot, "\(achievements.streak)", "day streak")
                item("clock.fill", Theme.accent, "\(achievements.totalHours)h", "fasted")
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tabHeader)
            .background(Theme.surface, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows your stats")
    }

    private func item(_ symbol: String, _ color: Color, _ value: String, _ label: String) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol).foregroundStyle(color)
            Text(value).font(Theme.Typeface.headline.monospacedDigit()).foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
        }
        .accessibilityLabel("\(value) \(label)")
    }
}
