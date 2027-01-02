import Foundation

/// A short line at the bottom of the page after a change, with a way back.
struct Message: Identifiable {
    let id = UUID()
    let text: String
    var undo: Undo?
}
