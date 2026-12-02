import SwiftUI

/// Comes up when a set is checked and leaves the table usable above it. The 84 pt clock counts down,
/// the bar drains in real time, −15 s / +15 s adjust it, and at zero it turns amber with "Go".
/// Swipe it down to dismiss.
struct RestPanel: View {
    let timer: RestTimer
    let onDismiss: () -> Void

    @State private var dragOffset: CGFloat = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.clockFrame, paused: timer.isDone)) { context in
            let remaining = timer.remaining(at: context.date)
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Capsule()
                    .fill(Theme.hairline)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.xxsBar)
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(timer.isDone ? "Rest over, next set" : "Rest")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(timer.isDone ? Theme.accent : Theme.muted)
                        Text(Formats.clock(remaining.rounded(.up)))
                            .font(Theme.Typeface.numeral)
                            .foregroundStyle(timer.isDone ? Theme.accent : Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.number)
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                            .accessibilityLabel("\(Int(remaining.rounded(.up))) seconds of rest left")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Button(timer.isDone ? "Go" : "Skip", systemImage: timer.isDone ? "play.fill" : "forward.end.fill", action: onDismiss)
                        .font(Theme.Typeface.button)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.table))
                        .buttonStyle(PressStyle())
                }
                DrainBar(fraction: timer.fraction(at: context.date), isDone: timer.isDone)
                HStack(spacing: Theme.Spacing.sm) {
                    adjustButton("−15 s", spoken: "15 seconds less", seconds: -15)
                    adjustButton("+15 s", spoken: "15 seconds more", seconds: 15)
                }
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: Theme.Size.restPanelMaxWidth)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.table))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.table)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .offset(y: dragOffset)
        .gesture(dismissDrag)
        .accessibilityAction(named: "Skip rest", onDismiss)
    }

    private func adjustButton(_ title: String, spoken: String, seconds: Int) -> some View {
        Button(title) { timer.adjust(by: seconds) }
            .accessibilityLabel(spoken)
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
            .buttonStyle(PressStyle())
            .disabled(timer.isDone)
            .opacity(timer.isDone ? Theme.Opacity.disabled : 1)
    }

    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: Theme.Spacing.xs)
            .onChanged { value in dragOffset = max(0, value.translation.height) }
            .onEnded { value in
                if value.translation.height > Theme.Size.panelDismiss {
                    onDismiss()
                }
                withAnimation(Motion.quick) { dragOffset = 0 }
            }
    }
}
