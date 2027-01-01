import SwiftData
import SwiftUI

/// A few words about one day of a habit.
struct MemoSheet: View {
    let ask: MemoAsk

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    @FocusState private var isFocused: Bool

    init(ask: MemoAsk) {
        self.ask = ask
        _text = State(initialValue: ask.habit.completion(on: ask.day)?.memo ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HabitRow(habit: ask.habit, detail: ask.day.start.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    TextField("How did it go?", text: $text, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .lineLimit(4...10)
                        .focused($isFocused)
                        .card()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
            .background(Theme.background)
            .navigationTitle("Memo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save) }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
        .onAppear { isFocused = true }
    }

    private func save() {
        HabitActions.setMemo(text.trimmingCharacters(in: .whitespacesAndNewlines), for: ask.habit, on: ask.day, in: context)
        dismiss()
    }
}
