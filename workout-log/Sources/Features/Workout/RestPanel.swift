import SwiftUI

/// The rest timer card that comes up when a set is checked: a ring counting down, −15 / +15 to adjust
/// it and Skip. At zero it turns green with "Go!" for a moment. Close it with X or swipe it down; the
/// table above stays usable.
struct RestPanel: View {
    let timer: RestTimer
    let onDismiss: () -> Void

    @State private var dragOffset: CGFloat = 0
    @State private var adjustTicks = 0
    @State private var adjustedUp = true

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.clockFrame, paused: timer.isDone)) { context in
            VStack(spacing: Theme.Spacing.md) {
                Capsule()
                    .fill(Theme.hairline)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.xxsBar)
                    .accessibilityHidden(true)
                HStack {
                    Text(timer.isDone ? "Rest over" : "Rest timer")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(timer.isDone ? Theme.success : Theme.ink)
                    Spacer()
                    Button("Close rest timer", systemImage: "xmark", action: onDismiss)
                        .labelStyle(.iconOnly)
                        .font(Theme.Icon.bar)
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                        .buttonStyle(PressStyle())
                }
                HStack(spacing: Theme.Spacing.md) {
                    adjustButton("−15", spoken: "15 seconds less", seconds: -15)
                    RestRing(
                        fraction: timer.fraction(at: context.date),
                        remaining: timer.remaining(at: context.date),
                        total: timer.total,
                        isDone: timer.isDone
                    )
                    adjustButton("+15", spoken: "15 seconds more", seconds: 15)
                }
                PrimaryButton(
                    title: timer.isDone ? "Go" : "Skip",
                    systemImage: timer.isDone ? "play.fill" : "forward.end.fill",
                    action: onDismiss
                )
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.md)
        .frame(maxWidth: Theme.Size.restPanelMaxWidth)
        .cardBackground(radius: Theme.Radius.hero)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .offset(y: dragOffset)
        .gesture(dismissDrag)
        .sensoryFeedback(adjustedUp ? .increase : .decrease, trigger: adjustTicks)
        .accessibilityAction(named: "Skip rest", onDismiss)
    }

    private func adjustButton(_ title: String, spoken: String, seconds: Int) -> some View {
        Button {
            adjustedUp = seconds > 0
            adjustTicks += 1
            timer.adjust(by: seconds)
        } label: {
            Text(title)
                .font(Theme.Typeface.button)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.button)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle(face: Theme.raised, lip: Theme.hairline, isEnabled: !timer.isDone))
        .disabled(timer.isDone)
        .accessibilityLabel(spoken)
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
