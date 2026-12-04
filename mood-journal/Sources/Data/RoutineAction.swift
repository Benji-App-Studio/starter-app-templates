import Foundation

/// What a routine task opens. Tasks with nothing to open are simply checked off.
enum RoutineAction: String, CaseIterable {
    case mood, gratitude, anxiety, worry, breathing, test, check

    var journalKind: JournalKind? {
        switch self {
        case .gratitude: .gratitude
        case .anxiety: .anxiety
        case .worry: .worry
        default: nil
        }
    }
}
