import Foundation

/// "5 exercises, 16 sets, 3 days ago" for routine rows.
enum RoutineMeta {
    static func line(_ routine: Routine) -> String {
        "\(Formats.count(routine.entries.count, "exercise")), \(Formats.count(routine.setCount, "set")), \(Formats.ago(routine.lastPerformedAt).lowercasedFirst)"
    }
}

extension String {
    /// "Done today" → "done today", for joining a phrase into a sentence.
    var lowercasedFirst: String {
        guard let first else { return self }
        return first.lowercased() + dropFirst()
    }
}
