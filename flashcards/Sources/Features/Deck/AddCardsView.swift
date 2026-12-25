import SwiftUI

/// Front, back, optional reverse card. The check mark saves and clears for the next card.
struct AddCardsView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var deck: Deck
    @State private var front = ""
    @State private var back = ""
    @State private var reverse = false
    @State private var previewBack = false
    @State private var added = 0
    @State private var toast: ToastMessage?
    @State private var confirmsClose = false
    @FocusState private var field: Field?

    private enum Field { case front, back }

    /// True when a side has words that are not saved yet.
    private var hasDraft: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canSave: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    side(title: "Front side", text: $front, field: .front, prompt: "Word, question or term")
                    side(title: "Back side", text: $back, field: .back, prompt: "Meaning, answer or definition")
                    Rectangle().fill(Theme.hairline).frame(height: 1)
                    Toggle(isOn: $reverse) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Reverse cards").font(Theme.Typeface.body)
                                Text("Also add a card from back to front").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            }
                        } icon: {
                            Image(systemName: "arrow.left.arrow.right").foregroundStyle(Theme.ink)
                        }
                    }
                    .tint(Theme.accent)

                    if canSave {
                        HStack {
                            SectionLabel(text: "Preview")
                            Spacer()
                            if reverse {
                                Text("\(previewBack ? 2 : 1)/2 cards")
                                    .font(Theme.Typeface.caption.weight(.semibold))
                                    .foregroundStyle(Theme.secondary)
                                    .contentTransition(.numericText())
                            }
                        }
                        Button { previewBack.toggle() } label: {
                            FlipCard(flipped: previewBack) {
                                FlashcardFace(text: front, caption: "Front", appearance: CardAppearance(deck: deck), minHeight: 180)
                            } back: {
                                FlashcardFace(text: back, caption: "Back", appearance: CardAppearance(deck: deck), minHeight: 180)
                            }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityHint("Shows the other side")
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.surface)
            .navigationTitle(added == 0 ? "Add cards" : "\(added) added")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") {
                        if hasDraft { confirmsClose = true } else { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save card", systemImage: "checkmark", action: save).disabled(!canSave)
                }
            }
            .interactiveDismissDisabled(hasDraft)
            // An alert, so both answers show. A confirmation popover draws only the destructive one.
            .alert("Discard this card?", isPresented: $confirmsClose) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) {}
            } message: {
                Text("The words you typed are not saved.")
            }
            .onAppear { field = .front }
            .toast($toast)
            .animation(Motion.step, value: canSave)
            .haptic(.selection, trigger: previewBack)
        }
    }

    private func side(title: String, text: Binding<String>, field: Field, prompt: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            FieldLabel(text: title)
            TextField(prompt, text: text, axis: .vertical)
                .lineLimit(2...6)
                .autocorrectionDisabled()
                .font(Theme.Typeface.body)
                .focused($field, equals: field)
                .padding(Theme.Spacing.md)
                .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(Theme.accent, lineWidth: self.field == field ? 1.5 : 0)
                }
        }
    }

    private func save() {
        guard canSave else { return }
        let f = front.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = back.trimmingCharacters(in: .whitespacesAndNewlines)
        deck.cards.append(Card(front: f, back: b, algorithm: deck.algorithm))
        var count = 1
        if reverse {
            deck.cards.append(Card(front: b, back: f, algorithm: deck.algorithm, createdAt: .now.addingTimeInterval(0.001)))
            count = 2
        }
        added += count
        toast = ToastMessage(text: count == 2 ? "2 cards added" : "Card added")
        front = ""
        back = ""
        previewBack = false
        field = .front
    }
}
