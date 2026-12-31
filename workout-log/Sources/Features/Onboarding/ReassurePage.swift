import SwiftUI

/// "You're in the right place" and "We've got you": Kip cheering, a big title, a line keyed to the
/// answers and Kip's tip card.
struct ReassurePage: View {
    let title: String
    let line: String
    let tip: OnboardingTip

    var body: some View {
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                Mascot(pose: .cheer, size: Theme.Size.mascotLarge)
                    .background { RayBurst() }
                VStack(spacing: Theme.Spacing.xs) {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(line)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                TipCard(tip: tip)
            }
        }
    }
}
