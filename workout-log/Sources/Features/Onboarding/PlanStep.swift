import StoreKit
import SwiftUI

/// "Your plan is ready": the goal and date, daily calories and macros, the workout plan, the
/// weight curve and an FAQ. Asks for an App Store rating once, when the page first appears.
struct PlanStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.requestReview) private var requestReview
    @Bindable var flow: OnboardingFlow
    @State private var shown = false

    var body: some View {
        let profile = model.profile
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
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
        // A zero-height bar whose background fills the status bar area, so the rings pass under it
        // instead of behind the clock.
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 0).background(Theme.background)
        }
        .sensoryFeedback(.success, trigger: shown)
        .onAppear {
            shown = true
            guard !flow.reviewAsked else { return }
            flow.reviewAsked = true
            requestReview()
        }
    }
}
