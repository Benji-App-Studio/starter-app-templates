import SwiftUI

/// The pause in the middle of the quiz: the journal painting in the open upper page, then the
/// title and three plain benefits settled just above the button.
struct BenefitsStep: View {
    let step: OnboardingStep

    var body: some View {
        ViewThatFits(in: .vertical) {
            VStack(spacing: 0) {
                Spacer(minLength: Theme.Spacing.lg)
                BreathingArt(name: "art-journal", height: Theme.Size.heroArt)
                Spacer(minLength: Theme.Spacing.section)
                words
                    .padding(.bottom, Theme.Spacing.lg)
            }
            .padding(.horizontal, Theme.Spacing.gutter)

            ScrollView {
                VStack(spacing: Theme.Spacing.section) {
                    BreathingArt(name: "art-journal", height: Theme.Size.heroArt)
                    words
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.lg)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Text(step.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.benefits) { benefit in
                    Label {
                        Text(benefit.text).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: benefit.symbol)
                            .foregroundStyle(Theme.accent)
                            .frame(width: 26)
                    }
                    .font(Theme.Typeface.callout)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.Spacing.sm)
        }
    }
}
