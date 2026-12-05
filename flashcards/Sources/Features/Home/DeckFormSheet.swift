import SwiftData
import SwiftUI

/// New deck, or rename an existing one.
struct DeckFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let deck: Deck?
    var folder: Folder?
    var onCreated: (Deck) -> Void = { _ in }
    @State private var name = ""
    @State private var emoji = "📘"
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TextField("Deck name", text: $name)
                        .font(Theme.Typeface.title)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(save)
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    SectionLabel(text: "Icon")
                    EmojiPicker(selection: $emoji)
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle(deck == nil ? "New deck" : "Rename deck")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(deck == nil ? "Create" : "Save", action: save).disabled(trimmed.isEmpty)
                }
            }
            .onAppear {
                if let deck {
                    name = deck.name
                    emoji = deck.emoji
                }
                focused = true
            }
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        if let deck {
            deck.name = trimmed
            deck.emoji = emoji
            deck.artName = nil
            dismiss()
        } else {
            let new = Deck(name: trimmed, emoji: emoji, sortIndex: context.nextDeckIndex())
            new.folder = folder
            context.insert(new)
            dismiss()
            onCreated(new)
        }
    }
}
