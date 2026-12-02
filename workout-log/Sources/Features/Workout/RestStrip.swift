import SwiftUI

/// The rest timer while the keyboard is up: one row with the time left, a thin draining bar and Skip,
/// so the field being typed into is never covered by the full panel.
struct RestStrip: View {
    let timer: RestTimer
    let onSkip: () -> Void

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.clockFrame, paused: timer.isDone)) { context in
            let remaining = timer.remaining(at: context.date)
            VStack(spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(timer.isDone ? "Rest over" : "Rest")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(timer.isDone ? Theme.accent : Theme.muted)
                    Text(Formats.clock(remaining.rounded(.up)))
                        .font(Theme.Typeface.numeralSmall)
                        .foregroundStyle(timer.isDone ? Theme.accent : Theme.ink)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel("\(Int(remaining.rounded(.up))) seconds of rest left")
                    Button(timer.isDone ? "Go" : "Skip", action: onSkip)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                        .buttonStyle(PressStyle())
                }
                DrainBar(fraction: timer.fraction(at: context.date), isDone: timer.isDone, height: Theme.Size.xxsBar)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(maxWidth: Theme.Size.restPanelMaxWidth)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.table)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
    }
}
