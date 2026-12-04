import Foundation

/// What Undo needs after "I smoked" restarted the counter.
struct SlipUndo: Identifiable, Equatable {
    let id = UUID()
    let previousQuitDate: Date?
    let slipDate: Date
}
