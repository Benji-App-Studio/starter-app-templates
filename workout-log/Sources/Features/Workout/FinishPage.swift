import Foundation

/// The pages after Finish, in order. The rank page only shows when an exercise ranked up.
enum FinishPage: Int, CaseIterable, Hashable {
    case hustle, ranks, streak, progress

    var buttonTitle: String {
        switch self {
        case .hustle, .streak: "Continue"
        case .ranks: "More gains ahead!"
        case .progress: "Finish"
        }
    }
}
