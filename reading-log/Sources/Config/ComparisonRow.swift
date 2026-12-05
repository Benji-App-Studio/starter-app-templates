import Foundation

/// One line of the Free / PRO table on the paywall.
nonisolated struct ComparisonRow: Identifiable, Sendable {
    var id: String { title }
    let title: String
    let isFree: Bool
}
