import Foundation

/// One sentence the coach can say. Each has a recording for each partner in `Resources/Voice`,
/// named `<partner>-<file>.m4a`. A line with no recording is read by the phone's own voice, so a
/// new move works before you record it.
enum CoachLine: Hashable {
    case hello(Partner)
    case firstUp(Exercise)
    case tapStart
    case count(Int)
    case go
    case tip(Exercise)
    case switchSides
    case rest
    case nextUp(Exercise)
    case roundDone(Int)
    case workoutComplete
    case greatWork

    var file: String {
        switch self {
        case .hello: "hello"
        case .firstUp(let move): "first-\(move.rawValue)"
        case .tapStart: "tap-start"
        case .count(let number): "count-\(number)"
        case .go: "go"
        case .tip(let move): "tip-\(move.rawValue)"
        case .switchSides: "switch-sides"
        case .rest: "rest"
        case .nextUp(let move): "next-\(move.rawValue)"
        case .roundDone(let round): "round-\(round)"
        case .workoutComplete: "complete"
        case .greatWork: "great-work"
        }
    }

    var text: String {
        switch self {
        case .hello(let partner): partner.hello
        case .firstUp(let move): "First up, \(move.title.lowercased())."
        case .tapStart: "Tap start when you're ready."
        case .count(let number): "\(number)"
        case .go: "Go."
        case .tip(let move): move.tip
        case .switchSides: "Switch sides."
        case .rest: "Rest."
        case .nextUp(let move): "Next up, \(move.title.lowercased())."
        case .roundDone(let round): "Round \(round) done."
        case .workoutComplete: "Workout complete."
        case .greatWork: "Great work."
        }
    }

    /// The silence after this line when another one follows it.
    var pause: TimeInterval {
        self == .go ? 0.9 : 0.4
    }

    /// Still said with "Counts only".
    var isCount: Bool {
        switch self {
        case .count, .go, .switchSides: true
        default: false
        }
    }
}
