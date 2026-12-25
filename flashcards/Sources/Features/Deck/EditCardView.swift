import SwiftData
import SwiftUI

struct EditCardView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let card: Card
    let deck: Deck
    @State private var front = ""
    @State private var back = ""
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var confirmsClose = false

    /// True when a side was changed and not saved.
    private var hasChanges: Bool { front != card.front || back != card.back }

    private var canSave: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Front side") {
                    TextField("Front", text: $front, axis: .vertical).lineLimit(1...6).autocorrectionDisabled()
                }
                Section("Back side") {
                    TextField("Back", text: $back, axis: .vertical).lineLimit(1...6).autocorrectionDisabled()
                }
                Section {
                    LabeledContent("Status", value: card.status(for: deck.algorithm).title(for: deck.algorithm))
                    LabeledContent("Reviews in a row", value: "\(card.reps)")
                    if let due = card.due {
                        LabeledContent("Next review", value: due.formatted(date: .abbreviated, time: .shortened))
                    }
                }
                Section {
                    Button(card.isFrozen ? "Unfreeze card" : "Freeze card", systemImage: "snowflake") { card.isFrozen.toggle() }
                    Button("Reset progress", systemImage: "arrow.counterclockwise") { confirmsReset = true }
                    Button("Delete card", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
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
                        card.front = front.trimmingCharacters(in: .whitespacesAndNewlines)
                        card.back = back.trimmingCharacters(in: .whitespacesAndNewlines)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear {
                front = card.front
                back = card.back
            }
            .interactiveDismissDisabled(hasChanges)
            // An alert, so both answers show. A confirmation popover draws only the destructive one.
            .alert("Discard your changes?", isPresented: $confirmsClose) {
                Button("Discard", role: .destructive) { dismiss() }
                Button("Keep editing", role: .cancel) {}
            } message: {
                Text("The card keeps the words it had.")
            }
            .confirmationDialog("Delete this card?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    context.delete(card)
                    dismiss()
                }
            } message: {
                Text("This action is irreversible.")
            }
            .confirmationDialog("Reset progress?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { card.resetProgress(algorithm: deck.algorithm) }
            } message: {
                Text("The card goes back to Not studied.")
            }
        }
    }
}
