import SwiftUI

/// "{App} PRO" above the paywall headline.
struct ProBadge: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text(AppConfig.name).font(Theme.Typeface.headline)
            Text("PRO")
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.onApricot)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, 2)
                .background(Theme.apricot, in: .capsule)
        }
        .foregroundStyle(Theme.ink)
    }
}
