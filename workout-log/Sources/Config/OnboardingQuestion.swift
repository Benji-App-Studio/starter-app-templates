import Foundation

/// A list question: Kip asks in the bubble, the options answer it.
struct OnboardingQuestion: Hashable, Sendable {
    /// Key the answer is stored under (`ProfileKey`).
    let id: String
    let bubble: String
    /// Optional accent title under the bubble.
    var title: String?
    let options: [OnboardingOption]
    /// Multi-select answers are stored comma-separated and show round checks.
    var isMulti = false
    var footnote: String?
}
