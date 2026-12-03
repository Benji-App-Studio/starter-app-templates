import Foundation

/// The first mix and timer, built from the onboarding answers.
struct NightPlan: Equatable, Sendable {
    let sounds: [MixSound]
    /// Minutes before the fade-out, or nil to play all night.
    let timerMinutes: Int?
    static let title = "Your first mix"
}
