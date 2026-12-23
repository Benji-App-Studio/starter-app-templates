import Foundation

nonisolated struct CSVRow: Sendable, Hashable {
    let front: String
    let back: String
}
