import SwiftUI

/// One sleep timer with a starry header, start and end times.
struct SleepForm: View {
    @Bindable var draft: LogDraft
    let timerChanged: () -> Void

    private var endBinding: Binding<Date> {
        $draft.end[default: draft.start]
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                VStack(spacing: Theme.Spacing.md) {
                    SleepStars(isRunning: draft.isRunning)
                    Text(Format.clock(draft.totalSeconds(at: context.date)))
                        .font(.system(size: 52, weight: .medium, design: .serif).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                        .accessibilityLabel("Total time \(Format.duration(TimeInterval(draft.totalSeconds(at: context.date))))")
                    Text("Total Time")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            PrimaryButton(title: draft.isRunning ? "Stop Timer" : "Start Timer",
                          fill: draft.isRunning ? Theme.apricot : Theme.accent,
                          foreground: draft.isRunning ? Theme.onApricot : Theme.onAccent) {
                if draft.isRunning { draft.stopTimer() } else { draft.startTimer(.single) }
                timerChanged()
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: draft.isRunning)

            FormGroup {
                DateRow(label: "Start Time", date: $draft.start)
                if !draft.isRunning {
                    DateRow(label: "End Time", date: endBinding, range: draft.start...Date.now.addingTimeInterval(86_400))
                }
            }
            .animation(Motion.card, value: draft.isRunning)
        }
    }
}
