import SwiftData
import SwiftUI

/// Name and cover of a deck, new or existing. The box above the field is printed as you type.
struct DeckFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let deck: Deck?
    var folder: Folder?
    var onCreated: (Deck) -> Void = { _ in }
    @State private var name: String
    @State private var cover: DeckCover
    @FocusState private var focused: Bool
    @State private var boxWidth: CGFloat = 128

    init(deck: Deck?, folder: Folder? = nil, onCreated: @escaping (Deck) -> Void = { _ in }) {
        self.deck = deck
        self.folder = folder
        self.onCreated = onCreated
        _name = State(initialValue: deck?.name ?? "")
        _cover = State(initialValue: deck?.cover ?? .standard)
    }

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            SheetHeader(title: deck == nil ? "New deck" : "Name and cover") { dismiss() }
                .padding(.horizontal, Theme.Spacing.md)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    DeckBox(cover: cover, title: trimmed.isEmpty ? "Your deck" : trimmed, width: boxWidth, standing: 3)
                        .animation(nil, value: name)
                    TextField("Deck name", text: $name)
                        .font(Theme.Typeface.body)
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(save)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 52)
                        .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                        .padding(.horizontal, Theme.Spacing.md)
                    CoverPicker(selection: $cover, printed: DeckCover.library.first { $0.id == deck?.libraryID })
                }
                .padding(.vertical, Theme.Spacing.xs)
            }
            // Beside the keyboard on a small phone the box gives way, so the name is never hidden.
            .onGeometryChange(for: CGFloat.self) { min(128, max(72, ($0.size.height - 100) / 1.42)) } action: { width in
                withAnimation(Motion.step) { boxWidth = width }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            PrimaryButton(title: deck == nil ? "Create deck" : "Save", isEnabled: !trimmed.isEmpty, action: save)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.surface)
        .presentationCornerRadius(Theme.Radius.tray)
        .task {
            guard deck == nil else { return }
            try? await Task.sleep(for: Motion.beforeKeyboard)
            focused = true
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        if let deck {
            deck.name = trimmed
            if cover != deck.cover { deck.coverID = cover.id }
            dismiss()
        } else {
            let new = Deck(name: trimmed, coverID: cover.id, sortIndex: context.nextDeckIndex())
            new.folder = folder
            context.insert(new)
            dismiss()
            onCreated(new)
        }
    }
}
