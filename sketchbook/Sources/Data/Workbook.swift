import Foundation

/// A short course of drawing exercises. Getting one adds a journal whose pages carry the exercises.
struct Workbook: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let exercises: [String]
    let band: UInt32

    var coverID: String { "workbook-\(id)" }
    var isFree: Bool { FreeTier.workbookIDs.contains(id) }
}
