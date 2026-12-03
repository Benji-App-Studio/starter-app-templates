import Foundation
import SwiftData

/// One transaction. Named `Entry` so it never collides with SwiftUI's `Transaction`.
/// Repeating entries share a `seriesID`; each occurrence is its own row once its date arrives.
@Model
final class Entry {
    var id = UUID()
    var kindRaw = EntryKind.expense.rawValue
    var amount = 0.0
    var date = Date.now
    var category: Category?
    var account: Account?
    var toAccount: Account?
    var repeatRaw = RepeatRule.never.rawValue
    var paid = true
    var note = ""
    var seriesID: UUID?
    var createdAt = Date.now

    var kind: EntryKind {
        get { EntryKind(rawValue: kindRaw) ?? .expense }
        set { kindRaw = newValue.rawValue }
    }

    var repeatRule: RepeatRule {
        get { RepeatRule(rawValue: repeatRaw) ?? .never }
        set { repeatRaw = newValue.rawValue }
    }

    init(kind: EntryKind, amount: Double, date: Date, category: Category?, account: Account?,
         toAccount: Account? = nil, repeatRule: RepeatRule = .never, paid: Bool = true, note: String = "") {
        self.kindRaw = kind.rawValue
        self.amount = amount
        self.date = date
        self.category = category
        self.account = account
        self.toAccount = toAccount
        self.repeatRaw = repeatRule.rawValue
        self.paid = paid
        self.note = note
        self.seriesID = repeatRule == .never ? nil : UUID()
    }

    /// The name a row shows: the note when there is one, else the category, else the kind.
    var title: String {
        if kind == .transfer {
            return "\(account?.name ?? "Account") → \(toAccount?.name ?? "Account")"
        }
        if !note.isEmpty { return note }
        return category?.name ?? kind.title
    }
}
