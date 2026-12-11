import Foundation

/// Undo and redo for the paint layer. Each step keeps only the box it changed, and old steps are
/// dropped once the history passes its memory budget.
struct UndoHistory {
    private(set) var undos: [UndoEntry] = []
    private(set) var redos: [UndoEntry] = []
    /// Bytes of pixel data the undo list may hold.
    private let budget = 96 * 1024 * 1024
    private let maxSteps = 60

    var canUndo: Bool { !undos.isEmpty }
    var canRedo: Bool { !redos.isEmpty }

    mutating func record(_ entry: UndoEntry) {
        undos.append(entry)
        redos.removeAll()
        trim()
    }

    mutating func popUndo() -> UndoEntry? {
        undos.popLast()
    }

    mutating func popRedo() -> UndoEntry? {
        redos.popLast()
    }

    mutating func pushRedo(_ entry: UndoEntry) {
        redos.append(entry)
    }

    mutating func pushUndoKeepingRedo(_ entry: UndoEntry) {
        undos.append(entry)
        trim()
    }

    private mutating func trim() {
        var total = undos.reduce(0) { $0 + $1.bytes.count }
        while undos.count > 1, total > budget || undos.count > maxSteps {
            total -= undos.removeFirst().bytes.count
        }
    }
}
