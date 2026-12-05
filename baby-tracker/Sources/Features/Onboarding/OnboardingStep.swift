import Foundation

/// The nine onboarding screens in order. Saying no to postpartum tracking skips `parentActivities`.
enum OnboardingStep: Int, CaseIterable, Comparable {
    case welcome, arrival, aboutYou, baby, babyActivities, postpartum, parentActivities, notifications, letter

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Steps that show the progress bar and a back button.
    var isQuestion: Bool { self != .welcome && self != .letter }

    /// 0...1 progress through the question steps.
    var progress: Double {
        Double(rawValue) / Double(Self.notifications.rawValue)
    }
}
