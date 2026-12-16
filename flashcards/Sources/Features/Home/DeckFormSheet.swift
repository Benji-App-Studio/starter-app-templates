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
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SheetHeader(title: deck == nil ? "New deck" : "Rename deck") { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if deck == nil {
                        Text("\(Text("Create your own deck.").foregroundStyle(Theme.ink)) Cards you write yourself are the ones you remember best.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        FieldLabel(text: "Deck name")
                        TextField("Deck name", text: $name)
                            .font(Theme.Typeface.body)
                            .focused($focused)
                            .submitLabel(.done)
                            .onSubmit(save)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: 52)
                            .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        FieldLabel(text: "Icon")
                        EmojiPicker(selection: $emoji)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            PrimaryButton(title: deck == nil ? "Create deck" : "Save", isEnabled: !trimmed.isEmpty, action: save)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.surface)
        .presentationCornerRadius(Theme.Radius.tray)
        .onAppear {
            if let deck {
                name = deck.name
                emoji = deck.emoji
            }
            focused = true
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
