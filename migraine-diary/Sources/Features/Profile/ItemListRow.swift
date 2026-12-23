import SwiftUI

/// Opens the arrange sheet for one list.
struct ItemListRow: View {
    let kind: ItemKind
    @State private var open = false

    var body: some View {
        Button {
            open = true
        } label: {
            LabeledContent {
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.faint)
            } label: {
                Label(kind.title, systemImage: kind.defaultSymbol)
            }
        }
        .sheet(isPresented: $open) { ArrangeItemsSheet(kind: kind) }
    }
}
