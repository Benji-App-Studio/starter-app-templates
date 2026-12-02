import SwiftData

/// What the fast sheet edits: a new past fast, or an existing one (finished or running).
enum EditorTarget: Identifiable {
    case new
    case edit(Fast)

    var id: PersistentIdentifier? {
        switch self {
        case .new: nil
        case .edit(let fast): fast.persistentModelID
        }
    }

    var fast: Fast? {
        switch self {
        case .new: nil
        case .edit(let fast): fast
        }
    }
}
