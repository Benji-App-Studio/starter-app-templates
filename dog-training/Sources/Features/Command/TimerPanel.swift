import SwiftUI

/// The timer stage: a ring counting down from 3:00, the tally of tries, and Pause/Resume and Finish.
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
                            .animation(Motion.tick, value: remaining)
                        VStack(spacing: Theme.Spacing.xxs) {
                            Text("Time left")
                                .font(Theme.Typeface.small)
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
                HStack(spacing: Theme.Spacing.sm) {
                    PrimaryButton(title: clock.isRunning ? "Pause" : "Resume", fill: Theme.surface, ink: Theme.ink) {
                        if clock.isRunning { clock.pause() } else { clock.start() }
                    }
                    PrimaryButton(title: "Finish", action: onFinish)
                }
                .dynamicTypeSize(...Theme.denseTypeLimit)
                LinkButton(title: "Back to instructions", action: onInstructions)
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
