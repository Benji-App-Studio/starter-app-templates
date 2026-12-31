import SwiftUI

/// A custom reminder: what it says and the times of the day it comes.
struct ReminderTimesEditor: View {
    @Binding var draft: ReminderDraft
    @Binding var open: String?

    var body: some View {
        VStack(spacing: 0) {
            FormGroup {
                FormField(label: "What to remind you of", text: $draft.title)
                ForEach(draft.times.indices, id: \.self) { index in
                    HStack(alignment: .top, spacing: 0) {
                        ReminderPickerRow(label: "Time \(index + 1)", value: Format.time(draft.times[index]), id: "time.\(index)", open: $open) {
                            DatePicker("Time \(index + 1)", selection: $draft.times[at: index, fallback: .now], displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                        }
                        Button {
                            open = nil
                            draft.times.remove(at: index)
                        } label: {
                            Image(systemName: "minus.circle")
                                .font(.title3.weight(.light))
                                .foregroundStyle(Theme.destructive)
                                .frame(width: Theme.Size.minTap, height: Theme.Size.row)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Remove time \(index + 1)")
                        .padding(.trailing, Theme.Spacing.xs)
                    }
                    .transition(Unfold())
                }
                Button {
                    draft.times.append(.now)
                    open = "time.\(draft.times.count - 1)"
                } label: {
                    Label("Add a time", systemImage: "plus")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.row)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            ReminderFootnote(text: "You'll get a reminder at each time, every day.")
        }
    }
}
