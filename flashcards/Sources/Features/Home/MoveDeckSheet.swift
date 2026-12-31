import SwiftData
import SwiftUI

/// Where a deck goes: Home or one of the folders.
struct MoveDeckSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Folder.sortIndex) private var folders: [Folder]
    let deck: Deck

    var body: some View {
        NavigationStack {
            List {
                row(title: "Home", emoji: "🏠", isSelected: deck.folder == nil) { deck.folder = nil }
                ForEach(folders) { folder in
                    row(title: folder.name, emoji: folder.emoji, isSelected: deck.folder == folder) { deck.folder = folder }
                }
            }
            .listPage()
            .navigationTitle("Move deck to")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(title: String, emoji: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            dismiss()
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Text(emoji).font(.title3).accessibilityHidden(true)
                Text(title).foregroundStyle(Theme.ink)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark").foregroundStyle(Theme.accent).fontWeight(.semibold)
                }
            }
            .frame(minHeight: Theme.Size.tap)
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
