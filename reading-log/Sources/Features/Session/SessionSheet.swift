import Foundation

/// The sheets the timer screen opens.
enum SessionSheet: Identifiable, Hashable {
    case startPage, end, note(NoteKind), character, countdown, plans

    var id: String {
        switch self {
        case .startPage: "start"
        case .end: "end"
        case let .note(kind): "note-\(kind.rawValue)"
        case .character: "character"
        case .countdown: "countdown"
        case .plans: "plans"
        }
    }
}
