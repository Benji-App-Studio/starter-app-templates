import Foundation

/// What usually stops someone. The answer changes the first habit, not only the words.
enum Obstacle: String, CaseIterable, Identifiable {
    case tooBig, forget, missed, bored

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tooBig: "I start too big"
        case .forget: "I forget about it"
        case .missed: "I miss a day and stop"
        case .bored: "It gets boring"
        }
    }

    /// The line on the plan that says what the app does about it.
    func promise(goal: String) -> String {
        switch self {
        case .tooBig: "We start small: \(goal) a day. You can raise it later."
        case .forget: "A reminder can ask you at the right time. You choose on the next page."
        case .missed: "A day you miss takes no ink away. The sheet waits for you."
        case .bored: "Each new sheet has other inks, so no two prints are the same."
        }
    }
}
