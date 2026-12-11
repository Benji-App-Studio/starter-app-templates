import Foundation
import SwiftData

/// Records that a one-time plan step is done, once.
enum StepMarker {
    static func mark(_ step: PlanStep, in context: ModelContext) {
        let raw = step.rawValue
        let existing = (try? context.fetchCount(FetchDescriptor<StepCompletion>(predicate: #Predicate { $0.step == raw }))) ?? 0
        guard existing == 0 else { return }
        context.insert(StepCompletion(step: step))
        try? context.save()
    }
}
