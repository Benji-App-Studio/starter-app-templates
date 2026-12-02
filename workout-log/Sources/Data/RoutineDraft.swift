import Foundation

/// The routine editor's working copy, saved all at once.
struct RoutineDraft {
    struct Item: Identifiable, Hashable {
        let exerciseID: String
        var targetSets: Int

        var id: String { exerciseID }
    }

    var name = ""
    var items: [Item] = []

    init() {}

    init(_ routine: Routine) {
        name = routine.name
        items = routine.orderedEntries.map { Item(exerciseID: $0.exerciseID, targetSets: $0.targetSets) }
    }

    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !items.isEmpty
    }

    var setCount: Int { items.reduce(0) { $0 + $1.targetSets } }

    /// Appends picked exercises that are not in the list yet, three sets each.
    mutating func append(_ ids: [String]) {
        for id in ids where !items.contains(where: { $0.exerciseID == id }) {
            items.append(Item(exerciseID: id, targetSets: TrainingOptions.defaultSets))
        }
    }
}
