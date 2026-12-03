import SwiftUI

extension View {
    /// Presents the transaction editor for `item`.
    func entryEditor(_ item: Binding<EntrySheet?>) -> some View {
        sheet(item: item) { sheet in
            switch sheet {
            case .new(let kind): EntryEditor(entry: nil, initialKind: kind)
            case .edit(let entry): EntryEditor(entry: entry, initialKind: entry.kind)
            }
        }
    }
}
