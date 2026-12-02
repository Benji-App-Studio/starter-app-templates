import Foundation

/// A start that waits on the user because another workout is still open.
struct PendingStart: Identifiable {
    let id = UUID()
    let routine: Routine?
    let activeName: String
    /// Sets already checked off in the open workout: what "Discard and start new" would delete.
    let activeChecked: Int
}
