import SwiftUI

/// "How do you feel?": positive and negative words to pick, a pencil to edit the lists, and Save.
struct FeelingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FeelingStore.self) private var store
    @Binding var selected: [String]
    @State private var picked: [String] = []
    @State private var group = FeelingStore.Group.positive
    @State private var edits = false

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.md) {
                Picker("Group", selection: $group) {
                    ForEach(FeelingStore.Group.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                ScrollView {
                    FlowLayout(spacing: Theme.Spacing.xs) {
                        ForEach(store.words(group), id: \.self) { word in
                            Chip(title: word, isOn: picked.contains(word)) { toggle(word) }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                PrimaryButton(title: "Save") {
                    selected = picked
                    dismiss()
                }
            }
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationTitle("How do you feel?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit feelings", systemImage: "pencil") { edits = true }
                }
            }
            .navigationDestination(isPresented: $edits) { FeelingsEditView() }
            .sensoryFeedback(.selection, trigger: picked)
        }
        .onAppear { picked = selected }
    }

    private func toggle(_ word: String) {
        if let index = picked.firstIndex(of: word) { picked.remove(at: index) } else { picked.append(word) }
    }
}
