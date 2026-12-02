import Foundation

/// A restart that can still be taken back: the run the slip ended and the one it started.
struct RestartUndo: Identifiable {
    let id = UUID()
    let ended: Attempt
    let started: Attempt
}
