import SwiftUI

/// The big "PRO" splash under the app's name, with sparkles and Kip lifting.
struct ProSplash: View {
    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl, from: 0) {
                VStack(spacing: 0) {
                    Text(AppConfig.name.uppercased())
                        .font(Theme.Typeface.splash)
                        .foregroundStyle(Theme.onHero)
                    Text(verbatim: "PRO")
                        .font(Theme.Typeface.splash.italic())
                        .foregroundStyle(LinearGradient(colors: [Theme.accent, Theme.gold], startPoint: .leading, endPoint: .trailing))
                }
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.label)
                .overlay(alignment: .topTrailing) { sparkle.offset(x: Theme.Spacing.xl) }
                .overlay(alignment: .bottomLeading) { sparkle.offset(x: -Theme.Spacing.xl) }
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                Mascot(pose: .lift)
                    .background {
                        Circle()
                            .fill(Theme.onHero.opacity(Theme.Opacity.tint))
                            .padding(-Theme.Spacing.xl)
                    }
            }
        }
    }

    private var sparkle: some View {
        Image(systemName: "sparkle")
            .font(Theme.Icon.large)
            .foregroundStyle(Theme.gold)
            .accessibilityHidden(true)
    }
}
