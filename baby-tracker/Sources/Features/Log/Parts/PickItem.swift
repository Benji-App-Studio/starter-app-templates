import Foundation

/// One line in a pushed pick list: a food, a medicine, a vaccine or a symptom.
struct PickItem: Identifiable, Hashable {
    var id: String { name }
    let name: String
    var detail: String?
    var icon: String?
}
