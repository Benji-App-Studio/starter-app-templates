import Foundation

/// What was done on which day, read from the day keys on every task.
struct Piles {
    struct Piece: Identifiable {
        let task: PlannerTask
        let key: String
        var id: String { "\(key)-\(task.id)" }
    }

    private let byKey: [String: [Piece]]
    let firstKey: String?
    /// The newest day on which something was done.
    let lastKey: String?

    init(_ tasks: [PlannerTask]) {
        var byKey: [String: [Piece]] = [:]
        for task in tasks where task.anchor == nil {
            for key in Set(task.completedKeys) where key != "inbox" {
                byKey[key, default: []].append(Piece(task: task, key: key))
            }
        }
        self.byKey = byKey.mapValues { $0.sorted { $0.task.startMinute < $1.task.startMinute } }
        firstKey = byKey.keys.min()
        lastKey = byKey.keys.max()
    }

    func on(_ day: Date) -> [Piece] { byKey[PlanDay.key(day)] ?? [] }

    func count(_ days: [Date]) -> Int { days.reduce(0) { $0 + on($1).count } }

    var total: Int { byKey.values.reduce(0) { $0 + $1.count } }
}
