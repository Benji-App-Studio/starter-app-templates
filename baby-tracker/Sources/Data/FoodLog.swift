import Foundation

/// One food inside a solids entry, with how it went.
struct FoodLog: Codable, Hashable, Identifiable, Sendable {
    var id: String { name }
    var name: String
    var category: String
    var amount: String?
    var reaction: String?
    var texture: String?
    var notes: String = ""
    var allergic = false
}
