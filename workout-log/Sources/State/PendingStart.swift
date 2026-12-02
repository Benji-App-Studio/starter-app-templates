import Foundation

/// A start that waits on the user because another workout is still open.
struct PendingStart: Identifiable {
    let id = UUID()
    let routine: Routine?
    let activeName: String
}
