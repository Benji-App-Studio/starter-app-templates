import Foundation

/// The Pro tour after a purchase: five feature pages, then "Your trial has started" when the
/// purchase started one.
enum ProTourPage: Int, CaseIterable, Hashable {
    case adFree, ranks, plans, meals, border, trial

    /// The numbered steps on the progress row; the trial page is the check after them.
    static let numberedCount = 5

    var buttonTitle: String { self == .border ? "I'm committed" : "Next" }

    /// The headline reads lead + highlight + tail, with the highlight in gold.
    var lead: String {
        switch self {
        case .adFree: "Stay focused with"
        case .ranks: "Target weak muscles and"
        case .plans: "Get workouts"
        case .meals: "Track your"
        case .border: "Show off your"
        case .trial: ""
        }
    }

    var highlight: String {
        switch self {
        case .adFree: "no ads, ever"
        case .ranks: "climb the ranks"
        case .plans: "made for you"
        case .meals: "meals and macros"
        case .border: "commitment"
        case .trial: ""
        }
    }

    var tail: String {
        switch self {
        case .adFree: ". Just you and your next set."
        case .ranks: ""
        case .plans: ", no guesswork"
        case .meals: " in a few taps"
        case .border: " to your best self"
        case .trial: ""
        }
    }

    /// The page after this one; the trial page only follows when a trial started.
    func next(includesTrial: Bool) -> ProTourPage? {
        guard let following = ProTourPage(rawValue: rawValue + 1) else { return nil }
        return following == .trial && !includesTrial ? nil : following
    }
}
