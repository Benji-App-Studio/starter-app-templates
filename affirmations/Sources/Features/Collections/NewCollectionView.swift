import SwiftData
import SwiftUI

/// Name a new collection. The field arrives filled with "Collection 1" so Save works at once.
struct NewCollectionView: View {
    var onCreate: (AffirmationCollection) -> Void = { _ in }
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var collections: [AffirmationCollection]
    @State private var name = ""
    @FocusState private var isFocused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            Text("Give your collection a name. You can rename it later.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            TextField("Collection name", text: $name)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(save)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.optionRow)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            Spacer()
            PrimaryButton(title: "Save", isEnabled: !trimmed.isEmpty, action: save)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.background)
        .navigationTitle("New collection")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if name.isEmpty { name = "Collection \(collections.count + 1)" }
            isFocused = true
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        let collection = AffirmationCollection(name: trimmed)
        context.insert(collection)
        onCreate(collection)
        dismiss()
    }
}
