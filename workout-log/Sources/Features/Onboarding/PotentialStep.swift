import SwiftUI

/// "You have so much potential": the rate chart and an encouraging line.
struct PotentialStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        QuestionPage(bubble: OnboardingConfig.potentialBubble(name: model.profile.displayName)) {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl) {
                RateChart()
                Text("\(OnboardingConfig.potentialLead) \(Text(OnboardingConfig.potentialAccent).foregroundStyle(Theme.accent))")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
