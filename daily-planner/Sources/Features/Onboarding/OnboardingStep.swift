import Foundation

/// The eleven onboarding steps, in the reference's order.
enum OnboardingStep: Int, CaseIterable {
    case welcome, timeline, helps, start, wake, bed, task, time, duration, color, summary

    /// The first three are an intro pager with a round arrow; the rest have a full-width button.
    var isIntro: Bool { rawValue < OnboardingStep.start.rawValue }
    var showsBack: Bool { rawValue > OnboardingStep.start.rawValue }
    var showsSkip: Bool { self != .summary }
}
