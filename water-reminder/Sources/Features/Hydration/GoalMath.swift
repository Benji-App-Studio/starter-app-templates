import Foundation

/// The daily goal from the onboarding answers: about 33 ml per kilogram of body weight, plus
/// allowances for activity and climate, rounded to 50 ml and kept between 1 and 6 litres.
/// Unanswered questions fall back to a 70 kg, mostly sitting, mild-climate day.
/// The option ids in `OnboardingConfig` must match the keys here.
enum GoalMath {
    static let minGoalMl = 1000
    static let maxGoalMl = 6000
    static let mlPerKg = 33
    static let roundingMl = 50
    static let fallbackKg = 70

    /// Midpoint of each weight range offered in onboarding, in kilograms.
    static let weightKg: [String: Int] = [
        "under-55": 50,
        "55-70": 62,
        "70-85": 77,
        "85-100": 92,
        "over-100": 105,
    ]

    /// Extra millilitres a day on top of the weight-based base.
    static let activityMl: [String: Int] = ["sitting": 0, "light": 250, "active": 500, "intense": 750]
    static let climateMl: [String: Int] = ["cool": 0, "warm": 250, "hot": 500]

    static func recommendedGoalMl(answers: [String: String]) -> Int {
        GoalBreakdown(answers: answers).goalMl
    }

    static func clamp(_ ml: Int) -> Int {
        min(maxGoalMl, max(minGoalMl, ml))
    }

    /// Rounded to the nearest 50 ml, halves away from zero as the original template did.
    static func rounded(_ ml: Int) -> Int {
        Int((Double(ml) / Double(roundingMl)).rounded()) * roundingMl
    }
}
