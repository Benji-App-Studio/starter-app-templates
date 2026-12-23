import Foundation
import SwiftData

/// One finished routine: a Kegel session, the core routine or a breathing round.
@Model
final class SessionRecord {
    var date: Date
    /// `RoutineKind` raw value.
    var kind: String
    /// Which of the day's three Kegel sessions (1–3); 0 for the other routines.
    var slot: Int
    var title: String
    var seconds: Int
    var reps: Int
    var level: Int

    init(date: Date = .now, kind: RoutineKind, slot: Int, title: String, seconds: Int, reps: Int, level: Int) {
        self.date = date
        self.kind = kind.rawValue
        self.slot = slot
        self.title = title
        self.seconds = seconds
        self.reps = reps
        self.level = level
    }

    var routineKind: RoutineKind {
        RoutineKind(rawValue: kind) ?? .kegel
    }
}
