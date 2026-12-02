import SwiftUI

/// The optional note on a ruled line, with the day choices under it. Return closes the keyboard and
/// hands back to the keypad; near the limit the line shows how many characters are left.
struct NoteAndDay: View {
    @Binding var note: String
    @Binding var spentAt: Date
    let existing: Date?
    var isNoteFocused: FocusState<Bool>.Binding

    static let noteLimit = 60
    /// The count appears once this few characters are left.
    private static let countFrom = 10

    var body: some View {
        let choices = DayChoice.choices(now: .now, existing: existing)
        let selectedDay = Calendar.current.startOfDay(for: spentAt)
        let left = max(0, Self.noteLimit - note.count)

        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.xs) {
                    TextField("Add a note", text: $note)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .textInputAutocapitalization(.sentences)
                        .submitLabel(.done)
                        .focused(isNoteFocused)
                        .onSubmit { isNoteFocused.wrappedValue = false }
                        .frame(minHeight: Theme.Size.hit)
                    if left <= Self.countFrom {
                        Text("\(left)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(left == 0 ? Theme.over : Theme.secondary)
                            .monospacedDigit()
                            .accessibilityLabel(left == 0 ? "Note is full, \(Self.noteLimit) characters at most" : "\(left) characters left")
                    }
                }
                Rule()
            }
            .onChange(of: note) { _, new in
                if new.count > Self.noteLimit { note = String(new.prefix(Self.noteLimit)) }
            }

            // Side by side when they fit, stacked at the largest text sizes.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) { chips(choices, selectedDay: selectedDay) }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) { chips(choices, selectedDay: selectedDay) }
            }
        }
    }

    private func chips(_ choices: [DayChoice], selectedDay: Date) -> some View {
        ForEach(choices) { choice in
            DayChip(title: choice.label, isSelected: choice.id == selectedDay) {
                spentAt = choice.date
            }
        }
    }
}
