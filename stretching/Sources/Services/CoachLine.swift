import Foundation

/// One sentence Noa can say. Each has a recording, `Resources/Voice/noa-<file>.m4a`, and its words are
/// the caption in the player. A pose you add has no recording yet, so the phone's own voice reads it
/// until you record one.
enum CoachLine: Hashable {
    case hello, settle
    case name(Pose)
    case cue(Pose)
    case switchSides, halfway
    /// 1 to 3.
    case breathe(Int)
    /// 3, 2 and 1.
    case count(Int)
    case release, last, complete
    case tryOne, firstDone

    var file: String {
        switch self {
        case .hello: "hello"
        case .settle: "settle"
        case .name(let pose): "name-\(pose.id)"
        case .cue(let pose): "cue-\(pose.id)"
        case .switchSides: "switch"
        case .halfway: "halfway"
        case .breathe(let number): "breathe-\(number)"
        case .count(let number): "count-\(number)"
        case .release: "release"
        case .last: "last"
        case .complete: "complete"
        case .tryOne: "try-one"
        case .firstDone: "how-was-that"
        }
    }

    var text: String {
        switch self {
        case .hello: "Hi, I'm Noa. Find a little space, and get comfortable."
        case .settle: "Take a slow breath in, and let it go."
        case .name(let pose): "\(pose.name)."
        case .cue(let pose): pose.cue
        case .switchSides: "Slowly, switch sides."
        case .halfway: "You're halfway. Let your shoulders soften."
        case .breathe(1): "Breathe in, and breathe out, slowly."
        case .breathe(2): "With each breath out, soften a little more."
        case .breathe: "Stay easy. There is no need to push."
        case .count(let number): "\(number)"
        case .release: "And gently release."
        case .last: "This is the last one."
        case .complete: "That's your class. Well done."
        case .tryOne: "Let's try one together."
        case .firstDone: "Nice. That was your first stretch."
        }
    }

    /// The silence after this line when another one follows it.
    var pause: TimeInterval {
        switch self {
        case .hello, .settle, .tryOne: 0.9
        default: 0.55
        }
    }

    /// Still said with "Counts only".
    var isCount: Bool {
        switch self {
        case .count, .switchSides: true
        default: false
        }
    }
}
