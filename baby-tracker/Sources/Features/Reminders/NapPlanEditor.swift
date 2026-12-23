import SwiftUI

/// Daytime hours, naps per day, and the schedule as fixed times or a wake windows timeline.
struct NapPlanEditor: View {
    @Binding var nap: NapDraft
    @Binding var open: String?

    var body: some View {
        VStack(spacing: 0) {
            FormGroup {
                ReminderPickerRow(label: "Wakes up in the morning", value: Format.minutesOfDay(nap.wake), id: "wake", open: $open) {
                    DatePicker("Wakes up in the morning", selection: $nap.wakeDate, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
                ReminderPickerRow(label: "Goes to bed at night", value: Format.minutesOfDay(nap.bed), id: "bed", open: $open) {
                    DatePicker("Goes to bed at night", selection: $nap.bedDate, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
            }
            ReminderFootnote(text: nap.wake < nap.bed
                             ? "Set your baby's daytime hours. Naptime reminders run between these hours."
                             : "Bedtime needs to be later than the morning wake-up.")

            FormGroup {
                ReminderPickerRow(label: "Naps per day", value: "\(nap.count)", id: "count", open: $open) {
                    Picker("Naps per day", selection: $nap.count) {
                        ForEach(1...5, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 160)
                }
                ReminderPickerRow(label: "Schedule", value: nap.usesWindows ? "Wake windows" : "Fixed times", id: "schedule", open: $open) {
                    Picker("Schedule", selection: $nap.usesWindows) {
                        Text("Fixed times").tag(false)
                        Text("Wake windows").tag(true)
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 120)
                }
                if nap.usesWindows {
                    WakeWindowTimeline(nap: $nap, open: $open)
                } else {
                    ForEach(nap.fixed.indices, id: \.self) { index in
                        ReminderPickerRow(label: "Nap \(index + 1)", value: Format.time(nap.fixed[index]), id: "nap.\(index)", open: $open) {
                            DatePicker("Nap \(index + 1)", selection: $nap.fixed.element(index, fallback: .now), displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                        }
                    }
                }
            }
            .padding(.top, Theme.Spacing.xl)
            .onChange(of: nap.count) { nap.resize() }
            ReminderFootnote(text: nap.usesWindows
                             ? "Each nap is planned from the end of the last one, assuming naps of about an hour. Logged sleep keeps it accurate."
                             : "You'll get a reminder at each time, every day.")
        }
    }
}
