import Foundation
import SwiftData

/// Writes the starter routines the answers lead to.
enum StarterSeeder {
    /// Writes the plan once, when Home or the Workout tab first opens.
    static func seedIfNeeded(model: AppModel, in context: ModelContext) {
        guard !model.routinesSeeded else { return }
        insert(model.starterPlan, in: context)
        model.routinesSeeded = true
    }

    private static func insert(_ plan: StarterPlan, in context: ModelContext) {
        let now = Date.now
        for (order, starter) in plan.routines.enumerated() {
            let routine = Routine(name: starter.name, order: order, createdAt: now)
            context.insert(routine)
            for (position, entry) in starter.entries.enumerated() {
                let item = RoutineEntry(exerciseID: entry.exerciseID, position: position, targetSets: entry.targetSets)
                context.insert(item)
                item.routine = routine
            }
        }
        try? context.save()
    }
}
