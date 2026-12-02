import Foundation

/// The first mix and timer, built from the onboarding answers.
struct NightPlan: Equatable, Sendable {
    let sounds: [MixSound]
    /// Minutes before the fade-out, or nil to play all night.
    let timerMinutes: Int?
    /// "Rain + Brown noise"
    let title: String
    /// How each answer shaped the plan, one line per answer, shown while the plan is built.
    let reasons: [String]
}
