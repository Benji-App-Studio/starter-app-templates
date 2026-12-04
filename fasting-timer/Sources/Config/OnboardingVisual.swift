import Foundation

/// The drawn picture on an info step. Each has its own view in `Features/Onboarding/Visuals`.
enum OnboardingVisual: Hashable, Sendable {
    case resultsCurve, achievable, testimonial, ringDemo, summary
    case macroCard, logWays, favourites, recents, fourHabits, weekStrip
    case dietCompare, mealChoice, activityTiles, savedMeals, mealCompare, nutritionReport
    case potential, withWithout, socialProof, goalFlag
}
