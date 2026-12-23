import SwiftUI

/// The row at the top of Today and Fast: stars on the left, the streak flame in the middle and
/// total hours fasted on the right, flat on the page.
struct AppHeader: View {
    let achievements: Achievements
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                item("star.fill", Theme.star, "\(achievements.stars)", "stars")
                Spacer(minLength: Theme.Spacing.md)
                item("flame.fill", Theme.apricot, "\(achievements.streak)", "day streak")
                Spacer(minLength: Theme.Spacing.md)
                item("clock.fill", Theme.accent, "\(achievements.totalHours)h", "fasted")
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tabHeader)
            .contentShape(.rect)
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
