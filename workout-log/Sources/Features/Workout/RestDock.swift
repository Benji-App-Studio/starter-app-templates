import SwiftUI

/// The rest timer, docked under the log: the time left with a draining bar, −15 / +15 and Skip in one
/// low row, so the next set stays in sight, also above the keyboard. At zero it fills with green, says
/// Go and drops away. Swipe it down to skip.
struct RestDock: View {
    let timer: RestTimer
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragOffset: CGFloat = 0
    @State private var adjustTicks = 0
    @State private var adjustedUp = true

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.clockFrame, paused: timer.isDone)) { context in
            let remaining = timer.remaining(at: context.date)
            VStack(spacing: Theme.Spacing.sm) {
                AdaptiveRow {
                    clock(remaining)
                } trailing: {
                    HStack(spacing: Theme.Spacing.xs) {
                        if !timer.isDone {
                            adjustButton("−15", spoken: "15 seconds less", seconds: -15)
                            adjustButton("+15", spoken: "15 seconds more", seconds: 15)
                        }
                        skipButton
                    }
                }
                DrainBar(fraction: timer.fraction(at: context.date), isDone: timer.isDone)
            }
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: Theme.Size.restDockMaxWidth)
        .background { floor }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .offset(y: dragOffset)
        .gesture(dismissDrag)
        .animation(Motion.reduced(Motion.sweep, reduceMotion: reduceMotion), value: timer.isDone)
        .sensoryFeedback(adjustedUp ? .increase : .decrease, trigger: adjustTicks)
        .accessibilityAction(named: "Skip rest", onSkip)
    }

    private func clock(_ remaining: TimeInterval) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: timer.isDone ? "bolt.fill" : "timer")
                .font(Theme.Icon.large)
                .foregroundStyle(timer.isDone ? Theme.onAccent : Theme.accent)
                .accessibilityHidden(true)
            Text(timer.isDone ? "Rest over" : Formats.clock(remaining.rounded(.up)))
                .font(Theme.Typeface.numeralMedium)
                .foregroundStyle(timer.isDone ? Theme.onAccent : Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(timer.isDone ? "Rest over" : "\(Int(remaining.rounded(.up))) seconds of rest left")
    }

    /// The card, with the green that runs across it when the rest is over.
    private var floor: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.hero)
            .fill(Theme.raised)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Rectangle()
                        .fill(Theme.success)
                        .frame(width: timer.isDone ? proxy.size.width : 0)
                }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.hero))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.hero)
                    .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
            }
            .shadow(color: .black.opacity(Theme.Opacity.tint), radius: Theme.Spacing.sm, y: Theme.Spacing.xxs)
    }

    private var skipButton: some View {
        Button(action: onSkip) {
            Text(timer.isDone ? "Go" : "Skip")
                .font(Theme.Typeface.button)
                .foregroundStyle(timer.isDone ? Theme.ink : Theme.onAccent)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(timer.isDone ? Theme.surface : Theme.accent, in: .rect(cornerRadius: Theme.Radius.button))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(timer.isDone ? "Go" : "Skip rest")
    }

    private func adjustButton(_ title: String, spoken: String, seconds: Int) -> some View {
        Button {
            adjustedUp = seconds > 0
            adjustTicks += 1
            timer.adjust(by: seconds)
        } label: {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.button))
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(spoken)
    }

    private var dismissDrag: some Gesture {
        DragGesture(minimumDistance: Theme.Spacing.xs)
            .onChanged { value in dragOffset = max(0, value.translation.height) }
            .onEnded { value in
                if value.translation.height > Theme.Size.dockDismiss {
                    onSkip()
                }
                withAnimation(Motion.quick) { dragOffset = 0 }
            }
    }
}
