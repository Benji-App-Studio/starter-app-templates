import Foundation
import SwiftData

/// The deletes Settings runs that `WorkoutActions` does not cover: meals and weigh-ins. One by one,
/// so @Query screens update.
enum DataWipe {
    /// Every workout, meal and weigh-in. Routines and custom exercises stay.
    static func deleteLogs(in context: ModelContext) {
        WorkoutActions.deleteAll(in: context)
        deleteNutritionAndWeight(in: context)
    }

    /// Everything the user created, for Reset app.
    static func deleteEverything(in context: ModelContext) {
        WorkoutActions.deleteEverything(in: context)
        deleteNutritionAndWeight(in: context)
    }

    private static func deleteNutritionAndWeight(in context: ModelContext) {
        let meals = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        meals.forEach(context.delete)
        let weighIns = (try? context.fetch(FetchDescriptor<BodyWeightEntry>())) ?? []
        weighIns.forEach(context.delete)
        try? context.save()
    }
}
