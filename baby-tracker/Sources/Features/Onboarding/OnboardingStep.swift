import Foundation

/// The nine onboarding screens in order. Saying no to postpartum tracking skips `parentActivities`.
enum OnboardingStep: Int {
    case welcome, arrival, aboutYou, baby, babyActivities, postpartum, parentActivities, notifications, letter

    /// Steps with a question: a back button, and the nest small at the top as the sign of how far it is.
    var isQuestion: Bool { self != .welcome && self != .letter }

    /// Steps without fields give the room to the nest.
    var hasLargeNest: Bool { !isQuestion || self == .arrival || self == .postpartum }

    /// How far round the nest is woven.
    var woven: Double { isQuestion ? Double(rawValue) / 8 : 1 }
}
