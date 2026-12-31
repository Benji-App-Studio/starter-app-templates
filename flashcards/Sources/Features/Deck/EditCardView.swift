import SwiftData
import SwiftUI

struct EditCardView: View {
    @Environment(\.dismiss) private var dismiss
    let card: Card
    /// The screen that opened this one deletes the card, after this one has closed.
    let onDelete: () -> Void
    @State private var draft: CardContent
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var confirmsClose = false

    init(card: Card, onDelete: @escaping () -> Void) {
        self.card = card
        self.onDelete = onDelete
        _draft = State(initialValue: card.content)
    }

    /// True when a side was changed and not saved.
    private var hasChanges: Bool { draft != card.content }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    CardSideEditor(title: "Front", prompt: "Word, question or term", side: $draft.front)
                    CardSideEditor(title: "Back", prompt: "Meaning, answer or definition", side: $draft.back)
                    facts
                    actions
                }
                .padding(Theme.Spacing.gutter)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.surface)
            .navigationTitle("Edit card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if hasChanges { confirmsClose = true } else { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        card.update(draft.trimmed)
                        dismiss()
                    }
                    .disabled(!draft.isComplete || !hasChanges)
                }
            }
            .interactiveDismissDisabled(hasChanges)
            // An alert, so both answers show. A confirmation popover draws only the destructive one.
            .alert("Discard your changes?", isPresented: $confirmsClose) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) {}
            } message: {
                Text("The card stays as it was.")
            }
            .haptic(.selection, trigger: card.isFrozen)
        }
    }

    private var facts: some View {
        let status = card.status(for: card.algorithm)
        return VStack(spacing: Theme.Spacing.sm) {
            LabeledContent("Status") {
                HStack(spacing: Theme.Spacing.xs) {
                    Circle().fill(status.color).frame(width: 9, height: 9)
                    Text(card.isFrozen ? "Frozen" : status.title(for: card.algorithm))
                }
            }
            LabeledContent("Right in a row", value: card.reps, format: .number)
            if let due = card.due {
                LabeledContent("Next review", value: due <= .now ? "Now" : due.formatted(date: .abbreviated, time: .omitted))
            }
        }
        .font(Theme.Typeface.callout)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private var actions: some View {
        VStack(spacing: Theme.Spacing.xs) {
            action(card.isFrozen ? "Unfreeze card" : "Freeze card", symbol: "snowflake") { card.isFrozen.toggle() }
            action("Start this card again", symbol: "arrow.counterclockwise") { confirmsReset = true }
                .confirmationDialog("Start this card again?", isPresented: $confirmsReset, titleVisibility: .visible) {
                    Button("Start again", role: .destructive) { card.resetProgress(algorithm: card.algorithm) }
                } message: {
                    Text("The card goes back to Not studied.")
                }
            action("Delete card", symbol: "trash", color: Theme.danger) { confirmsDelete = true }
                .confirmationDialog("Delete this card?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                } message: {
                    Text("You cannot get it back.")
                }
        }
    }

    private func action(_ title: String, symbol: String, color: Color = Theme.ink, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
