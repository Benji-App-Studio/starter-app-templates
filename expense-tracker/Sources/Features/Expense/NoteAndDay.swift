import SwiftUI

/// The optional note on a ruled line, with the day choices under it.
struct NoteAndDay: View {
    @Binding var note: String
    @Binding var spentAt: Date
    let existing: Date?

    var body: some View {
        let choices = DayChoice.choices(now: .now, existing: existing)
        let selectedDay = Calendar.current.startOfDay(for: spentAt)

        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            VStack(spacing: 0) {
                TextField("Add a note", text: $note)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .submitLabel(.done)
                    .frame(minHeight: Theme.Size.hit)
                Rule()
            }
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(choices) { choice in
                    DayChip(title: choice.label, isSelected: choice.id == selectedDay) {
                        spentAt = choice.date
                    }
                }
            }
        }
    }
}
