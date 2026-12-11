import Foundation

/// One round chip in the skin diary.
nonisolated struct DiaryOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let symbol: String
    var tint: Tint = .peach
}
