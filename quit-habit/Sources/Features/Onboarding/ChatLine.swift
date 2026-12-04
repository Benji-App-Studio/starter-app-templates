import Foundation

/// One line of the mascots' chat pages.
struct ChatLine: Identifiable, Hashable {
    let art: Art
    let text: String

    var id: String { text }
}
