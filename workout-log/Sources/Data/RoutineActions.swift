import Foundation
import SwiftData

/// Saving and deleting routines from the editor.
enum RoutineActions {
    /// Writes the editor's draft: a new routine, or the existing one renamed with its list replaced.
    /// Returns false when the store could not write it.
    @discardableResult
    static func save(_ draft: RoutineDraft, to routine: Routine?, in context: ModelContext) -> Bool {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let target: Routine
        if let routine {
            target = routine
            target.name = name
            let old = target.entries
            target.entries.removeAll()
            for entry in old { context.delete(entry) }
        } else {
            let all = (try? context.fetch(FetchDescriptor<Routine>())) ?? []
            target = Routine(name: name, order: (all.map(\.order).max() ?? -1) + 1)
            context.insert(target)
        }
        for (position, item) in draft.items.enumerated() {
            let entry = RoutineEntry(exerciseID: item.exerciseID, position: position, targetSets: item.targetSets)
            context.insert(entry)
            entry.routine = target
        }
        do {
            try context.save()
            return true
        } catch {
            return false
        }
    }

    /// Past workouts logged from it stay in history.
    static func delete(_ routine: Routine, in context: ModelContext) {
        context.delete(routine)
        try? context.save()
    }
}
