import SwiftUI

/// The three things the app does, as plain lines with a symbol each.
struct WelcomePointsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            ForEach(OnboardingConfig.welcomePoints) { point in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: point.symbol)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.symbolColumn)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(point.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(point.body)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
