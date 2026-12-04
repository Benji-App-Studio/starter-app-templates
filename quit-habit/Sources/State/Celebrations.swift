import Observation

/// The root queue of trophy and goal moments. `MainView` shows the next one whenever no sheet is up,
/// so a trophy won inside a flow appears after that flow closes.
@Observable
final class Celebrations {
    private(set) var queue: [Celebration] = []

    func enqueue(_ celebration: Celebration) {
        guard !queue.contains(celebration) else { return }
        queue.append(celebration)
    }

    func popFirst() -> Celebration? {
        queue.isEmpty ? nil : queue.removeFirst()
    }

    func clear() {
        queue.removeAll()
    }
}
