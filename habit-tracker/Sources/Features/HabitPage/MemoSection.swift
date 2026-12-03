import SwiftData
import SwiftUI

/// A note for the chosen day, then every earlier note, newest first.
struct MemoSection: View {
    let habit: Habit
    let day: Date

    @Environment(\.modelContext) private var context
    @State private var text = ""
    @FocusState private var focused: Bool

    private var past: [Completion] {
        habit.completions
            .filter { !$0.memo.isEmpty && $0.day != DayMath.dayKey(day) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(day.formatted(date: .abbreviated, time: .omitted))
                    .font(Theme.Typeface.captionStrong)
                    .foregroundStyle(Theme.secondary)
                TextField("How did it go?", text: $text, axis: .vertical)
                    .font(Theme.Typeface.body)
                    .lineLimit(3...6)
                    .focused($focused)
                    .onSubmit(save)
                    .onChange(of: focused) { _, isFocused in if !isFocused { save() } }
            }
            .card()

            ForEach(past, id: \.day) { entry in
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(entry.day)
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.secondary)
                    Text(entry.memo)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
                .card()
            }
        }
        .onAppear { text = habit.completion(on: day)?.memo ?? "" }
    }

    private func save() {
        guard text != (habit.completion(on: day)?.memo ?? "") else { return }
        HabitActions.setMemo(text, for: habit, on: day, in: context)
    }
}
