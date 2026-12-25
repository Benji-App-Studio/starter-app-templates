import Foundation

/// A small fact on an entry card: where the craving came, what helped, how confident the day felt.
struct DiaryTag: Identifiable {
    let text: String
    var symbol: String?
    var art: Art?

    var id: String { text }
}
