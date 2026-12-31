import SwiftUI

/// "Your plan is ready": the goal and date, daily calories and macros, the workout plan, the
/// weight curve and an FAQ.
struct PlanStep: View {
    @Environment(AppModel.self) private var model
    @State private var shown = false

    var body: some View {
        let profile = model.profile
        ScrollView {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                PlanHeadline(profile: profile, units: model.units)
                DailyRecommendationCard(profile: profile)
                WorkoutPlanCard(profile: profile)
                WeightCurveCard(profile: profile, units: model.units)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(OnboardingConfig.faqTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(OnboardingConfig.faq) { item in
                        FAQRow(item: item)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        // Any space above keeps the scroll view out of the status bar, so the rings never pass behind
        // the clock.
        .padding(.top, Theme.Line.hairline)
        .sensoryFeedback(.success, trigger: shown)
        .onAppear { shown = true }
    }
}
