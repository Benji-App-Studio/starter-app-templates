import SwiftUI

/// "You're in good hands": the comparison chart and a neutral line from `OnboardingConfig`.
struct GoodHandsStep: View {
    var body: some View {
        QuestionPage(bubble: OnboardingConfig.goodHandsBubble) {
            RackStack(alignment: .center, spacing: Theme.Spacing.xl) {
                ComparisonChart()
                Text("\(Text(OnboardingConfig.goodHandsLead).foregroundStyle(Theme.accent)) \(OnboardingConfig.goodHandsRest)")
                    .foregroundStyle(Theme.ink)
                    .font(Theme.Typeface.title)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
