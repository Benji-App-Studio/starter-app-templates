import SwiftData
import SwiftUI

/// The things logged many times a day, two in a row.
struct QuickTiles: View {
    let cards: [CardKind]
    let entries: [LogEntry]
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let rows = typeSize.isAccessibilitySize ? cards.map { [$0] } : cards.pairs
        Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
            ForEach(rows, id: \.self) { row in
                GridRow {
                    ForEach(row) { card in
                        tile(card).gridCellColumns(row.count == 1 ? 2 : 1)
                    }
                }
            }
        }
    }

    private func tile(_ card: CardKind) -> some View {
        let kinds = card.kinds.filter { kind in model.activities.contains { $0.kind == kind } }
        let own = entries.filter { kinds.contains($0.kind) }
        return QuickTile(card: card, entries: own) {
            // The kind used last opens first; the sheet has the switch to the others.
            if let kind = own.first?.kind ?? kinds.first { navigator.log(kind, for: profileID, model: model) }
        } open: { entry in
            navigator.edit(entry)
        } stop: { entry in
            LogBook.stop(entry, context: context, model: model)
        }
    }
}
