import Foundation

/// One round chip in the skin diary.
nonisolated struct DiaryOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let symbol: String
    /// A small painted icon drawn instead of the symbol.
    var icon: String?
    var tint: Tint = .peach
}
