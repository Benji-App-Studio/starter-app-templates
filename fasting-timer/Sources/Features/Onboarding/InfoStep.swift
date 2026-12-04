import SwiftUI

/// An info page: a heading, a drawn visual and Continue.
struct InfoStep: View {
    let title: String
    let subtitle: String?
    let visual: OnboardingVisual
    let profile: Profile
    let onNext: () -> Void

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle, centered: true) {
            visualView
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }

    @ViewBuilder private var visualView: some View {
        switch visual {
        case .resultsCurve: ResultsCurveVisual()
        case .achievable: AchievableVisual(profile: profile)
        case .testimonial: TestimonialVisual()
        case .ringDemo: RingDemoVisual()
        case .summary: SummaryVisual(profile: profile)
        case .macroCard: MacroCardVisual()
        case .logWays:
            CompareCards(left: CompareCards.Column(title: "Quick add", lines: ["Name and energy", "Done in seconds"], symbol: "bolt"),
                         right: CompareCards.Column(title: "Full entry", lines: ["Portion and macros", "Saved for next time"], symbol: "list.bullet.rectangle"),
                         highlightsBoth: true)
        case .favourites: MealListVisual(symbol: "heart.fill", tint: Theme.apricot)
        case .recents: MealListVisual(symbol: "clock.arrow.circlepath", tint: Theme.accent)
        case .fourHabits: FourHabitsVisual()
        case .weekStrip: WeekStripVisual()
        case .dietCompare:
            CompareCards(left: CompareCards.Column(title: "Strict diet", lines: ["Short-lived results", "Ignores your routine", "Same food every day"], symbol: "xmark"),
                         right: CompareCards.Column(title: "Your plan", lines: ["Built to last", "Fits your schedule", "Food you enjoy"], symbol: "checkmark"))
        case .mealChoice: MealChoiceVisual()
        case .activityTiles: ActivityTilesVisual()
        case .savedMeals: SavedMealsVisual()
        case .mealCompare:
            CompareCards(left: CompareCards.Column(title: "Typical diet meals", lines: ["Long prep", "Plain and beige", "Hard to stick to"], symbol: "xmark"),
                         right: CompareCards.Column(title: "Your meals", lines: ["10-minute ideas", "Colourful plates", "Meals you like"], symbol: "checkmark"))
        case .nutritionReport: NutritionReportVisual(profile: profile)
        case .potential: PotentialVisual()
        case .withWithout: WithWithoutVisual()
        case .socialProof: SocialProofVisual()
        case .goalFlag: GoalFlagVisual(profile: profile)
        }
    }
}
