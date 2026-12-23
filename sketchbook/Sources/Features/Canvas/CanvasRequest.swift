import Foundation

/// Opens the canvas on a page of a journal.
struct CanvasRequest: Identifiable {
    let journal: Journal
    let pageIndex: Int

    var id: String { "\(journal.id)-\(pageIndex)" }
}
