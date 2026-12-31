import SwiftUI

/// Front, back and an optional reverse card. "Add" keeps the page open and clears it for the next card.
struct AddCardsView: View {
    @Environment(\.dismiss) private var dismiss
    let deck: Deck
    @State private var draft = CardContent(front: CardSide(text: ""), back: CardSide(text: ""))
    @State private var addsReverse = false
    @State private var isTurned = false
    @State private var added = 0
    @State private var toast: ToastMessage?
    @State private var confirmsClose = false
    @FocusState private var field: Field?

    private enum Field { case front, back }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    CardSideEditor(title: "Front", prompt: "Word, question or term", side: $draft.front)
                        .focused($field, equals: .front)
                    CardSideEditor(title: "Back", prompt: "Meaning, answer or definition", side: $draft.back)
                        .focused($field, equals: .back)
                    Toggle(isOn: $addsReverse) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Add the reverse too").font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                            Text("A second card that asks from back to front").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                    .tint(Theme.accent)
                    if draft.isComplete { preview }
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.surface)
            .navigationTitle(added == 0 ? "New card" : added == 1 ? "1 card added" : "\(added) cards added")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") {
                        if draft.hasDraft { confirmsClose = true } else { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", action: save).disabled(!draft.isComplete)
                }
            }
            .interactiveDismissDisabled(draft.hasDraft)
            // An alert, so both answers show. A confirmation popover draws only the destructive one.
            .alert("Discard this card?", isPresented: $confirmsClose) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) {}
            } message: {
                Text("It is not in the deck yet.")
            }
            .task {
                try? await Task.sleep(for: Motion.beforeKeyboard)
                field = .front
            }
            .toast($toast)
            .animation(Motion.step, value: draft.isComplete)
            .haptic(.selection, trigger: isTurned)
            .haptic(.success, trigger: added)
        }
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("How it looks")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            StudyCard(content: draft.trimmed, appearance: CardAppearance(deck: deck), isTurned: isTurned)
                .frame(height: 260)
                .onTapGesture { isTurned.toggle() }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint("Turns the card over")
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private func save() {
        guard draft.isComplete else { return }
        let content = draft.trimmed
        deck.cards.append(Card(content: content, algorithm: deck.algorithm))
        if addsReverse {
            deck.cards.append(Card(content: content.reversed, algorithm: deck.algorithm, createdAt: .now.addingTimeInterval(0.001)))
        }
        added += addsReverse ? 2 : 1
        toast = ToastMessage(text: addsReverse ? "2 cards added" : "Card added")
        draft = CardContent(front: CardSide(text: ""), back: CardSide(text: ""))
        isTurned = false
        field = .front
    }
}
