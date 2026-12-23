import SwiftData
import SwiftUI

/// Reorder one list by dragging, hide items you never use, and delete ones you added.
struct ArrangeItemsSheet: View {
    let kind: ItemKind

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var items: [DiaryItem]
    @State private var adding = false

    init(kind: ItemKind) {
        self.kind = kind
        let raw = kind.rawValue
        _items = Query(filter: #Predicate<DiaryItem> { $0.kindRaw == raw }, sort: \DiaryItem.order)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(items) { item in
                        HStack(spacing: Theme.Spacing.sm) {
                            ItemArt(uid: item.uid, symbol: item.symbol, size: Theme.Size.miniArt,
                                    tint: item.hidden ? Theme.faint : Theme.accent)
                                .opacity(item.hidden ? Theme.disabledOpacity : 1)
                            Text(item.name)
                                .foregroundStyle(item.hidden ? Theme.faint : Theme.ink)
                            Spacer()
                            Button {
                                item.hidden.toggle()
                                try? context.save()
                            } label: {
                                Image(systemName: item.hidden ? "eye.slash" : "eye")
                                    .foregroundStyle(item.hidden ? Theme.faint : Theme.muted)
                                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                    .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.hidden ? "Show \(item.name)" : "Hide \(item.name)")
                        }
                        .deleteDisabled(!item.custom)
                    }
                    .onMove(perform: move)
                    .onDelete(perform: delete)
                } footer: {
                    Text("Drag the handle to reorder. Hidden items stay in old records. Items you added can be deleted with the minus button.")
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle(kind.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Add", systemImage: "plus") { adding = true }
                }
            }
            .sheet(isPresented: $adding) {
                AddItemSheet(kind: kind)
            }
            .sensoryFeedback(.selection, trigger: items.map(\.hidden))
        }
    }

    private func move(from source: IndexSet, to destination: Int) {
        var ordered = items
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in ordered.enumerated() {
            item.order = index
        }
        try? context.save()
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets where items[index].custom {
            context.delete(items[index])
        }
        try? context.save()
    }
}
