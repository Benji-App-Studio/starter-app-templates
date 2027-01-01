import Foundation

/// Where a new person is between the first launch and the app. Saved, so quitting midway comes back to
/// the same screen. A purchase anywhere goes straight to `mealtimes`.
enum Funnel: String {
    case quiz
    case paywall
    /// The yearly plan at the welcome price, shown once after "Not now".
    case offer
    /// Saved as "notifications", the name of this step in version 1.
    case mealtimes = "notifications"
    case firstMeal
    case app

    /// Reads a saved stage. Version 1 had two more: the wheel in front of the offer, and a page with the
    /// daily goal that is now a part of the quiz.
    init(saved: String?) {
        switch saved {
        case "wheel": self = .offer
        case "dailyGoal": self = .firstMeal
        default: self = saved.flatMap(Funnel.init(rawValue:)) ?? .quiz
        }
    }
}
