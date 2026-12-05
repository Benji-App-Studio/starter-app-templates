import SwiftUI

/// The pause in the middle of the quiz: the journal painting, then three plain benefits.
struct BenefitsStep: View {
    let step: OnboardingStep

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }
                .scrollIndicators(.hidden)
        }
    }

    private var content: some View {
            VStack(spacing: Theme.Spacing.section) {
                BreathingArt(name: "art-journal", height: Theme.Size.heroArt)
                Text(step.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(OnboardingConfig.benefits) { benefit in
                        Label {
                            Text(benefit.text).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.section)
            .padding(.vertical, Theme.Spacing.md)
    }
}
