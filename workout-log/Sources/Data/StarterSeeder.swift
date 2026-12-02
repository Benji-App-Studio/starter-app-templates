import Foundation
import SwiftData

/// Writes the starter routines for the experience answer.
enum StarterSeeder {
    /// The onboarding plan step: replaces whatever an earlier visit to the step wrote, so going back
    /// and changing the experience answer rewrites the routines. Before onboarding is done there are
    /// no routines of the user's own to lose.
    static func writeForOnboarding(_ plan: StarterPlan, model: AppModel, in context: ModelContext) {
        if let existing = try? context.fetch(FetchDescriptor<Routine>()) {
            for routine in existing { context.delete(routine) }
        }
        insert(plan, in: context)
        model.routinesSeeded = true
    }

    /// Fallback for Home and Routines: writes the plan once if onboarding never did.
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
