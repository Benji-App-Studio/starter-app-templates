import SwiftUI

/// "Feelings": add a word, remove one, or drag to reorder.
struct FeelingsEditView: View {
    @Environment(FeelingStore.self) private var store
    @State private var adds = false

    var body: some View {
        List {
            Section {
                Button { adds = true } label: {
                    Label("Add new feeling", systemImage: "plus.circle.fill")
                        .foregroundStyle(Theme.accent)
                }
            }
            ForEach(FeelingStore.Group.allCases) { group in
                Section(group.title) {
                    ForEach(store.words(group), id: \.self) { Text($0) }
                        .onDelete { store.remove($0, from: group) }
                        .onMove { store.move($0, to: $1, in: group) }
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .navigationTitle("Feelings")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $adds) {
            NewFeelingView().toastHost()
        }
    }
}
