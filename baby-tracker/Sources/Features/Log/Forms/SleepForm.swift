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
                    NestBowl(scene: draft.isRunning ? .asleep : .awake)
                        .frame(width: Theme.Size.sleepBowl)
                        .padding(.bottom, Theme.Spacing.xs)
                    HStack(spacing: 0) {
                        TimerReadout(seconds: draft.totalSeconds(at: context.date), showsHours: true, isRunning: draft.isRunning)
                        EditTimeButton(label: "Edit sleep time", isHidden: draft.isRunning) { editing = true }
                            .padding(.trailing, -Theme.Spacing.sm)
                    }
                    TimerPill(title: draft.isRunning ? "Stop timer" : "Start timer", isRunning: draft.isRunning) {
                        if draft.isRunning { draft.stopTimer() } else { draft.startTimer(.single) }
                        timerChanged()
                    }
                    .padding(.top, Theme.Spacing.xxs)
                    .sensoryFeedback(.impact(weight: .medium), trigger: draft.isRunning)
                }
            }
            .formBlock(vertical: Theme.Spacing.lg)

            LogDateRow(label: "Start time", date: $draft.start)
            if !draft.isRunning {
                LogDateRow(label: "End time", date: $draft.end[default: draft.start],
                           range: draft.start...max(draft.start, Date.now), isSet: draft.end != nil)
                if let end = draft.end, end < draft.start {
                    Text("The end has to come after the start.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.destructive)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.vertical, Theme.Spacing.sm)
                }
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
