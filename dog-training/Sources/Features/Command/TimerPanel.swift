import SwiftUI

/// The timer stage: a ring counting down from 3:00, the tally of tries, then Pause while it runs,
/// or Resume over Finish while it is paused, and an outlined way back to the instructions.
struct TimerPanel: View {
    let clock: SessionClock
    let successes: Int
    let attempts: Int
    let onGotIt: () -> Void
    let onNotYet: () -> Void
    let onInstructions: () -> Void
    let onFinish: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let remaining = clock.remaining(at: context.date)
                    ZStack {
                        Circle().stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                        Circle()
                            .trim(from: 0, to: remaining / clock.length)
                            .stroke(Theme.accent, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .motion(Motion.tick, value: remaining)
                        VStack(spacing: Theme.Spacing.xxs) {
                            Text("TIME LEFT")
                                .font(Theme.Typeface.badge)
                                .tracking(1.2)
                                .foregroundStyle(Theme.muted)
                            Text(Duration.seconds(remaining.rounded(.up)).formatted(.time(pattern: .minuteSecond)))
                                .font(Theme.Typeface.timer.monospacedDigit())
                                .foregroundStyle(Theme.ink)
                                .contentTransition(.numericText(countsDown: true))
                                .animation(Motion.tick, value: Int(remaining))
                        }
                    }
                    .frame(width: Theme.Size.timerRing, height: Theme.Size.timerRing)
                    .onChange(of: context.date) { _, now in clock.check(at: now) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(Duration.seconds(remaining.rounded(.up)).formatted(.units(allowed: [.minutes, .seconds])))
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                VStack(spacing: Theme.Spacing.sm) {
                    Text("\(successes) of \(attempts) tries right")
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    HStack(spacing: Theme.Spacing.sm) {
                        tallyButton("Not yet", symbol: "arrow.counterclockwise", fill: Theme.surface, ink: Theme.ink, action: onNotYet)
                        tallyButton("Got it!", symbol: "hand.tap.fill", fill: Theme.mint, ink: Theme.onMint, action: onGotIt)
                    }
                }
                VStack(spacing: Theme.Spacing.sm) {
                    if clock.isRunning {
                        PrimaryButton(title: "Pause", fill: Theme.surface, ink: Theme.ink) { clock.pause() }
                            .transition(.opacity)
                    } else {
                        PrimaryButton(title: "Resume") { clock.start() }
                            .transition(.opacity)
                        PrimaryButton(title: "Finish", fill: Theme.surface, ink: Theme.ink, action: onFinish)
                            .transition(.opacity)
                    }
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                Button(action: onInstructions) {
                    Label("Back to instructions", systemImage: "list.bullet")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.segment)
                        .overlay { Capsule().strokeBorder(Theme.outline, lineWidth: Theme.Stroke.hairline) }
                        .frame(minHeight: Theme.Size.tapTarget)
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .animation(Motion.quick, value: clock.isRunning)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private func tallyButton(_ title: String, symbol: String, fill: Color, ink: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                .background(fill, in: .rect(cornerRadius: Theme.Radius.row))
                .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
    }
}
