import Foundation

/// What the entry editor opens for.
enum EntrySheet: Identifiable {
    case new(EntryKind, Category? = nil)
    /// Money between accounts, from the page of this one.
    case transfer(Account)
    case edit(Entry)

    var id: String {
        switch self {
        case .new(let kind, let category): "new-\(kind.rawValue)-\(category?.id.uuidString ?? "")"
        case .transfer(let account): "transfer-\(account.id.uuidString)"
        case .edit(let entry): entry.id.uuidString
        }
    }

    var entry: Entry? {
        if case .edit(let entry) = self { return entry }
        return nil
    }
}
