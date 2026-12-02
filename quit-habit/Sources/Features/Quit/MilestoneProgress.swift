import Foundation

/// Where a run stands on the trail: what is reached, what is next and how far along the way to it.
nonisolated struct MilestoneProgress: Equatable {
    let reached: [Milestone]
    let next: Milestone?
    /// 0...1 from the last reached milestone (or the start) to the next one.
    let progress: Double
    /// Time until `next`; 0 once every milestone is reached.
    let remaining: TimeInterval

    init(startedAt: Date, now: Date) {
        let elapsed = max(0, now.timeIntervalSince(startedAt))
        let reached = Milestone.all.filter { $0.after <= elapsed }
        self.reached = reached
        guard let next = Milestone.all.first(where: { $0.after > elapsed }) else {
            self.next = nil
            progress = 1
            remaining = 0
            return
        }
        let previous = reached.last?.after ?? 0
        self.next = next
        progress = (elapsed - previous) / (next.after - previous)
        remaining = next.after - elapsed
    }

    var nextIndex: Int? { next == nil ? nil : reached.count }

    /// How much of the half-segment above the node at `index` is filled (0...1).
    func topFill(at index: Int) -> Double {
        if index < reached.count { return 1 }
        guard index == nextIndex else { return 0 }
        return index == 0 ? progress : max(0, progress * 2 - 1)
    }

    /// How much of the half-segment below the node at `index` is filled (0...1).
    func bottomFill(at index: Int) -> Double {
        if index < reached.count - 1 { return 1 }
        guard let nextIndex, index == nextIndex - 1 else { return 0 }
        return min(1, progress * 2)
    }
}
