import SwiftUI

/// "Countdown": read for a set time. Shows the time left once it is running.
struct CountdownRow: View {
    let session: ActiveSession
    let isDone: Bool
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "hourglass")
                .font(.title3)
                .foregroundStyle(isDone ? Theme.forest : Theme.accent)
                .contentTransition(.symbolEffect(.replace))
            VStack(alignment: .leading, spacing: 0) {
                Text("Countdown")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                if isDone {
                    Text("Time's up. The clock is paused.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.forest)
                } else if session.countdown != nil {
                    TimelineView(.periodic(from: .now, by: 1)) { timeline in
                        let left = Int(session.remaining(at: timeline.date) ?? 0)
                        Text("\(ReadingFormat.clock(left)) left")
                            .font(Theme.Typeface.caption)
                            .monospacedDigit()
                            .foregroundStyle(Theme.muted)
                            .contentTransition(.numericText(countsDown: true))
                            .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: left)
                    }
                } else {
                    Text("Read for a set time")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            Spacer(minLength: Theme.Spacing.xs)
            Button(action: action) {
                Text(session.countdown == nil ? "START" : "CHANGE")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                    .background(Theme.accent, in: .capsule)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(session.countdown == nil ? "Start a countdown" : "Change the countdown")
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .animation(Motion.quick, value: isDone)
    }
}
