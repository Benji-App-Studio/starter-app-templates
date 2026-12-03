import SwiftUI

/// Kicker, title and body at the top of an onboarding page, left-aligned on the sky.
struct StepHeader: View {
    let step: OnboardingStep
    var alignment: HorizontalAlignment = .leading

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
                Text(step.body)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.onSkySecondary)
            }
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
