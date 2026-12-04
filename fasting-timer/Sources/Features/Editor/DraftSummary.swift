import SwiftUI

/// The draft's length against its goal; the goal turns gold once the length reaches it.
struct DraftSummary: View {
    let draft: FastDraft
    let isRunning: Bool
    let now: Date

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let length = draft.duration(at: now)
        let reached = length >= TimeInterval(draft.goalHours) * 3600
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(isRunning ? "Fasting so far" : "Duration")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text(length > 0 ? FastFormat.duration(length) : "None")
                    .font(Theme.Typeface.stat)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .contentTransition(reduceMotion ? .opacity : .numericText(value: length))
                    .animation(Motion.tick, value: length)
            }
            Spacer(minLength: Theme.Spacing.md)
            VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                Text("Goal")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text("\(draft.goalHours) h")
                    .font(Theme.Typeface.stat)
                    .monospacedDigit()
                    .foregroundStyle(reached ? Theme.success : Theme.ink)
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .accessibilityElement(children: .combine)
    }
}
