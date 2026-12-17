import SwiftData
import SwiftUI

/// The tiles for one list: the "None" tile first, then the person's visible items in their order.
struct ItemGrid: View {
    let kind: ItemKind
    @Bindable var draft: LogDraft
    var onMedication: (ItemRef) -> Void = { _ in }

    @Query private var items: [DiaryItem]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs, alignment: .top), count: 3)

    init(kind: ItemKind, draft: LogDraft, onMedication: @escaping (ItemRef) -> Void = { _ in }) {
        self.kind = kind
        self.draft = draft
        self.onMedication = onMedication
        let raw = kind.rawValue
        _items = Query(filter: #Predicate<DiaryItem> { $0.kindRaw == raw && !$0.hidden }, sort: \DiaryItem.order)
    }

    var body: some View {
        let picked = draft.selectedUIDs(kind)
        LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
            ItemTile(name: kind.exclusiveTitle, art: kind.exclusiveArt, symbol: kind.exclusiveSymbol,
                     isSelected: draft.answeredNone.contains(kind)) {
                draft.toggleNone(kind)
            }
            ForEach(items) { item in
                ItemTile(name: item.name, art: ItemCatalog.art(for: item.uid), symbol: item.symbol, isSelected: picked.contains(item.uid),
                         badge: badge(for: item)) {
                    tap(item)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: picked)
    }

    private func badge(for item: DiaryItem) -> String? {
        guard kind == .medication, let med = draft.medication(item.uid) else { return nil }
        return "×\(med.amountText)"
    }

    private func tap(_ item: DiaryItem) {
        if kind == .medication {
            if draft.medication(item.uid) == nil {
                draft.setDose(item.ref, amount: 1, takenAt: .now)
            }
            onMedication(item.ref)
        } else {
            draft.toggle(item.ref, kind: kind)
        }
    }
}
