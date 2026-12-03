import Foundation

/// What the transaction editor opens for.
enum EntrySheet: Identifiable {
    case new(EntryKind)
    case edit(Entry)

    var id: String {
        switch self {
        case .new(let kind): "new-\(kind.rawValue)"
        case .edit(let entry): entry.id.uuidString
        }
    }
}
