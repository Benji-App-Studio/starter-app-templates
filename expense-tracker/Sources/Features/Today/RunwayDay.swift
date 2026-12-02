import Foundation

/// One column of the month runway.
struct RunwayDay: Identifiable {
    enum Phase {
        case past, today, future
    }

    let id: Int
    let phase: Phase
    /// Share of the runway height the spend fills, 0...1.
    let fill: Double
    let isOver: Bool
}
