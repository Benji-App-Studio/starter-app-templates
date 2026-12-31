import Foundation
import SwiftData

/// Reads a CSV file picked in Files and adds its rows as cards.
enum CardImporter {
    enum Failure: Error { case unreadable, empty }

    static func rows(from url: URL) throws -> [CSVRow] {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let text = CSV.decode(data) else { throw Failure.unreadable }
        let rows = CSV.parse(text)
        guard !rows.isEmpty else { throw Failure.empty }
        return rows
    }

    static func add(_ rows: [CSVRow], to deck: Deck) {
        let base = Date.now
        for (offset, row) in rows.enumerated() {
            let card = Card(front: row.front, back: row.back, algorithm: deck.algorithm,
                            createdAt: base.addingTimeInterval(Double(offset) * 0.001))
            deck.cards.append(card)
        }
    }
}
