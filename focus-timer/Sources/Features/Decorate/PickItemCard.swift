import SwiftUI

/// "Pick something to add!": the slot's choices in two columns, then CONFIRM or CANCEL.
struct PickItemCard: View {
    @Environment(RoomStore.self) private var room
    let slot: RoomSlot
    let onChoose: (DecorItem) -> Void
    let onClear: () -> Void
    let onCancel: () -> Void
    @State private var selected: DecorItem?

    var body: some View {
        CardShell(title: "PICK SOMETHING TO ADD!", onClose: onCancel) {
            Text(slot.title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.inkSoft)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
                ForEach(Catalog.items(for: slot)) { item in
                    ItemTile(
                        item: item,
                        owned: room.owns(item),
                        placed: room.item(in: slot) == item,
                        selected: selected == item
                    ) { selected = item }
                }
            }
            if room.item(in: slot) != nil {
                HStack(spacing: Theme.Spacing.md) {
                    Button("TAKE IT OUT", action: onClear)
                        .buttonStyle(.pair(.coral))
                    confirm.buttonStyle(.pair(.cream))
                }
            } else {
                confirm.buttonStyle(.compact(.cream, height: Theme.Size.smallButton))
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
        .onAppear { selected = room.item(in: slot) }
    }

    private var confirm: some View {
        Button("CONFIRM") { if let selected { onChoose(selected) } }
            .disabled(selected == nil || selected == room.item(in: slot))
    }
}
