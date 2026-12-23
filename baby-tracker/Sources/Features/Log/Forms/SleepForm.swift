import SwiftUI

/// One sleep timer under the moon and stars, with start and end times.
struct SleepForm: View {
    @Bindable var draft: LogDraft
    let timerChanged: () -> Void
    @State private var editing = false

    var body: some View {
        FormGroup {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                VStack(spacing: Theme.Spacing.xs) {
                    SleepStars(isRunning: draft.isRunning)
                    Text("Total Time")
                        .font(.system(.title3, design: .serif))
                        .foregroundStyle(Theme.ink)
                    HStack(spacing: 0) {
                        TimerReadout(seconds: draft.totalSeconds(at: context.date), showsHours: true, isRunning: draft.isRunning)
                        EditTimeButton(label: "Edit sleep time", isHidden: draft.isRunning) { editing = true }
                            .padding(.trailing, -Theme.Spacing.sm)
                    }
                    TimerPill(title: draft.isRunning ? "Stop Timer" : "Start Timer", isRunning: draft.isRunning) {
                        if draft.isRunning { draft.stopTimer() } else { draft.startTimer(.single) }
                        timerChanged()
                    }
                    .padding(.top, Theme.Spacing.xxs)
                    .sensoryFeedback(.impact(weight: .medium), trigger: draft.isRunning)
                }
            }
            .ledgerSection(vertical: Theme.Spacing.lg)

            LogDateRow(label: "Start Time", date: $draft.start)
            if !draft.isRunning {
                LogDateRow(label: "End Time", date: $draft.end[default: draft.start],
                           range: draft.start...Date.now.addingTimeInterval(86_400), isSet: draft.end != nil)
            }
        }
        .animation(Motion.card, value: draft.isRunning)
        .sheet(isPresented: $editing) {
            DurationSheet(title: "Sleep time", seconds: draft.totalSeconds(at: .now), showsHours: true) { value in
                let finish = draft.end ?? .now
                draft.end = finish
                draft.start = finish.addingTimeInterval(-TimeInterval(value))
            }
        }
    }
}
