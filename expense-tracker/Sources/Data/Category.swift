import Foundation
import SwiftData

/// A spending or income category. `limit` is its budget for one period; nil means no budget.
@Model
final class Category {
    var id = UUID()
    var name = ""
    var symbol = "tag"
    var colorIndex = 0
    var order = 0
    var kindRaw = CategoryKind.expense.rawValue
    var limit: Double?
    @Relationship(deleteRule: .nullify, inverse: \Entry.category) var entries: [Entry] = []

    var kind: CategoryKind {
        get { CategoryKind(rawValue: kindRaw) ?? .expense }
        set { kindRaw = newValue.rawValue }
    }

    init(name: String, symbol: String, colorIndex: Int, order: Int, kind: CategoryKind, limit: Double? = nil) {
        self.name = name
        self.symbol = symbol
        self.colorIndex = colorIndex
        self.order = order
        self.kindRaw = kind.rawValue
        self.limit = limit
    }
}
