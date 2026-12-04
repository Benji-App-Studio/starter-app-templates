import SwiftUI

/// "You're in the right place" and "We've got you": a big title, a line keyed to the answers and
/// Kip's tip card, with Kip cheering above.
struct ReassurePage: View {
    let title: String
    let line: String
    let tip: OnboardingTip

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .cheer, size: Theme.Size.mascotMedium, breathes: true)
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(line)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                TipCard(tip: tip)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollIndicators(.hidden)
    }
}
