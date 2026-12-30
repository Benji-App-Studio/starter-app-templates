import Observation

/// What was won and not shown yet. `MainView` takes all of it at once when no page is up, so one action
/// never leads to a row of pages.
@Observable
final class Celebrations {
    private(set) var queue: [Celebration] = []

    func enqueue(_ celebration: Celebration) {
        guard !queue.contains(celebration) else { return }
        queue.append(celebration)
    }

    func takeAll() -> Moment? {
        guard !queue.isEmpty else { return nil }
        defer { queue.removeAll() }
        return Moment(
            trophies: queue.compactMap { if case .trophy(let win) = $0 { win } else { nil } },
            goals: queue.compactMap { if case .goal(let goal) = $0 { goal } else { nil } }
        )
    }

    func clear() {
        queue.removeAll()
    }
}
