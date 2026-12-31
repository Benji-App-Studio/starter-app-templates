import SwiftUI

/// The last step: the program you start with, and the time of day for it. The light in the room follows
/// the time you choose.
struct StartPanel: View {
    @Binding var chosenHour: RoomHour?
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @State private var remind = false
    @State private var time = ReminderClock.date(from: 19 * 60)
    @State private var isWorking = false

    var body: some View {
        let program = model.startProgram
        PanelLayout {
            VStack(spacing: Theme.Spacing.xxs) {
                WrittenText(text: "When do you like to stretch?", delay: 0.2)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle(for: program))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .risesIn(3)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            ReminderPicker(isOn: $remind, time: $time)
                .risesIn(5)
        } buttons: {
            PrimaryButton(title: "Start \(program.title)", isLoading: isWorking) { start(program) }
                .risesIn(8)
            SecondaryButton(title: "Look around first", action: onDone)
                .disabled(isWorking)
                .risesIn(9)
        }
        .onChange(of: remind) { chosenHour = remind ? RoomHour(at: time) : nil }
        .onChange(of: time) { if remind { chosenHour = RoomHour(at: time) } }
    }

    private func subtitle(for program: StretchProgram) -> String {
        let first = program.days.first?.stretchClass
        let day = first.map { "Day 1 is \($0.title), \($0.minutes(at: model.level)) min." } ?? ""
        // Without Pro you start on the free program, and we say so.
        return program.isFree && !model.entitled ? "\(program.title) is free. \(day)" : day
    }

    private func start(_ program: StretchProgram) {
        isWorking = true
        Task {
            let isReminderSet = await model.join(program, remind: remind, at: ReminderClock.minutes(from: time))
            onDone()
            guard !isReminderSet else { return }
            // Home is there by then.
            try? await Task.sleep(for: .seconds(2.6))
            model.sayNotificationsAreOff()
        }
    }
}
