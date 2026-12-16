import SwiftUI

/// Kicker, title and lede at the top of an onboarding page, centred on the sky.
struct StepHeader: View {
    let step: OnboardingStep
    var alignment: HorizontalAlignment = .center

    var body: some View {
        VStack(alignment: alignment, spacing: Theme.Spacing.xs) {
            if let kicker = step.kicker {
                Text(kicker)
                    .font(Theme.Typeface.kicker)
                    .foregroundStyle(Theme.moon)
            }
            Text(step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.onSky)
                .accessibilityAddTraits(.isHeader)
            if !step.body.isEmpty {
                // Config copy may mark words in **bold**, as the reference does for its key figures.
                Text(LocalizedStringKey(step.body))
                    .font(Theme.Typeface.lede)
                    .foregroundStyle(Theme.onSkySecondary)
                    .padding(.top, Theme.Spacing.xxs)
            }
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
        .padding(.horizontal, alignment == .center ? Theme.Spacing.xs : 0)
        .fixedSize(horizontal: false, vertical: true)
    }
}
