import Foundation

/// A category with a budget, in one period.
struct Envelope: Identifiable {
    let category: Category
    /// What goes in at the start of each period.
    let limit: Double
    /// What stayed in from the period before; below zero when it was overspent.
    let carried: Double
    /// What came from other envelopes, minus what went to them.
    let moved: Double
    let spent: Double

    var id: UUID { category.id }
    /// Everything that was in it this period.
    var filled: Double { limit + carried + moved }
    var left: Double { filled - spent }
    var isOver: Bool { left < -0.004 }
    var isEmpty: Bool { left < 0.005 }

    /// How far the notes stand out, 0...1. A little money always shows a little paper.
    var level: Double {
        guard !isEmpty else { return 0 }
        return max(min(left / max(filled, limit), 1), 0.1)
    }
}
