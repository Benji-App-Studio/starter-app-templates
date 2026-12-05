import Foundation

struct Food: Identifiable, Hashable, Sendable {
    var id: String { name }
    let name: String
    let category: String
    let icon: String
}
