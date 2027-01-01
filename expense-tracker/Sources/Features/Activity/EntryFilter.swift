import Foundation

/// The chips chosen in the filter sheet. Empty sets mean "any".
struct EntryFilter: Equatable {
    enum Status: String, CaseIterable, Identifiable {
        case paid, unpaid
        var id: String { rawValue }
        var title: String { self == .paid ? "Paid" : "Not paid" }
    }

    var kinds: Set<EntryKind> = []
    var statuses: Set<Status> = []
    var accounts: Set<UUID> = []
    var categories: Set<UUID> = []
    var repeatingOnly = false

    /// How many choices are on, for the number on the button.
    var count: Int { kinds.count + statuses.count + accounts.count + categories.count + (repeatingOnly ? 1 : 0) }
    var isActive: Bool { count > 0 }

    func matches(_ entry: Entry) -> Bool {
        if !kinds.isEmpty, !kinds.contains(entry.kind) { return false }
        if !statuses.isEmpty, !statuses.contains(entry.paid ? .paid : .unpaid) { return false }
        if !accounts.isEmpty {
            let ids = [entry.account?.id, entry.toAccount?.id].compactMap(\.self)
            if !ids.contains(where: accounts.contains) { return false }
        }
        if !categories.isEmpty {
            guard let id = entry.category?.id, categories.contains(id) else { return false }
        }
        if repeatingOnly, entry.repeatRule == .never { return false }
        return true
    }
}
