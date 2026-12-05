import SwiftUI

/// Daytime hours, naps per day, and the schedule as fixed times or wake windows.
struct NapPlanEditor: View {
    @Binding var nap: NapDraft

    var body: some View {
        Section {
            DatePicker("Wakes up in the morning", selection: $nap.wakeDate, displayedComponents: .hourAndMinute)
            DatePicker("Goes to bed at night", selection: $nap.bedDate, displayedComponents: .hourAndMinute)
        } header: {
            Text("Daytime Hours")
        } footer: {
            Text("Set your baby's daytime hours. Naptime reminders run between these hours.")
        }
        Section("Naps per day") {
            Picker("Naps per day", selection: $nap.count) {
                ForEach(1...5, id: \.self) { Text("\($0)").tag($0) }
            }
            .pickerStyle(.segmented)
            .onChange(of: nap.count) { nap.resize() }
        }
        Section {
            Picker("Schedule", selection: $nap.usesWindows) {
                Text("Fixed Times").tag(false)
                Text("Wake Windows").tag(true)
            }
            .pickerStyle(.segmented)
            if nap.usesWindows {
                Label("Good morning at \(Format.minutesOfDay(nap.wake))", systemImage: "sunrise")
                ForEach(nap.windows.indices, id: \.self) { index in
                    Stepper(value: $nap.windows[index], in: 30...300, step: 15) {
                        VStack(alignment: .leading) {
                            Text("\(Format.duration(TimeInterval(nap.windows[index] * 60))) wake window")
                            Text("then Nap \(index + 1)").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                }
            } else {
                ForEach(nap.fixed.indices, id: \.self) { index in
                    DatePicker("Nap \(index + 1)", selection: $nap.fixed[index], displayedComponents: .hourAndMinute)
                }
            }
        } header: {
            Text("Schedule")
        } footer: {
            Text(nap.usesWindows
                 ? "Each nap is planned from the end of the last one, assuming naps of about an hour. Logged sleep keeps it accurate."
                 : "You'll get a reminder at each time, every day.")
        }
    }
}
