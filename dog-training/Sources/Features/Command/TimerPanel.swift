import SwiftUI

/// The words' place while the timer runs: the time left over a leash that gets shorter, the tries so far,
/// and the two buttons that count them.
struct TimerPanel: View {
    let clock: SessionClock
    let successes: Int
    let attempts: Int
    let onGotIt: () -> Void
    let onNotYet: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let remaining = clock.remaining(at: context.date)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(Duration.seconds(remaining.rounded(.up)).formatted(.time(pattern: .minuteSecond)))
                            .font(Theme.Typeface.timer.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(countsDown: true))
                            .motion(Motion.tick, value: Int(remaining))
                        LeashLine(left: remaining / clock.length)
                            .motion(.linear(duration: 1), value: remaining)
                    }
                    .onChange(of: context.date) { _, now in clock.check(at: now) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(Duration.seconds(remaining.rounded(.up)).formatted(.units(allowed: [.minutes, .seconds])))
                }
                .comesIn(0)
                HStack(spacing: Theme.Spacing.sm) {
                    tallyButton("Not yet", symbol: "arrow.counterclockwise", fill: Theme.surface, ink: Theme.ink, action: onNotYet)
                    tallyButton("Got it!", symbol: "hand.tap.fill", fill: Theme.mint, ink: Theme.onMint, action: onGotIt)
                }
                .comesIn(1)
                ZStack {
                    if attempts == 0 {
                        Text("Count every try. \"Got it!\" also clicks.")
                            .transition(WordSwap())
                    } else {
                        Text("\(successes) of \(attempts) tries right")
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(successes)))
                            .transition(WordSwap())
                    }
                }
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.muted)
                .motion(Motion.quick, value: attempts)
                .comesIn(2)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private func tallyButton(_ title: String, symbol: String, fill: Color, ink: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tally)
                .background(fill, in: .rect(cornerRadius: Theme.Radius.card))
                .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
    }
}

/// The time as a leash: a slack line with a hand loop, reeled in to the loop as the time runs out.
private struct LeashLine: View {
    let left: Double

    var body: some View {
        ZStack {
            Leash().stroke(Theme.track, style: StrokeStyle(lineWidth: 7, lineCap: .round))
            Leash().trim(from: 0, to: max(left, 0.001)).stroke(Theme.mint, style: StrokeStyle(lineWidth: 7, lineCap: .round))
        }
        .frame(height: 30)
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private nonisolated struct Leash: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            // The hand loop first, so it is the last thing left.
            path.addArc(center: CGPoint(x: rect.minX + 13, y: rect.midY), radius: 12, startAngle: .degrees(0), endAngle: .degrees(359.9), clockwise: false)
            path.addCurve(to: CGPoint(x: rect.midX, y: rect.midY + 2),
                          control1: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.maxY + 8),
                          control2: CGPoint(x: rect.minX + rect.width * 0.36, y: rect.maxY + 4))
            path.addCurve(to: CGPoint(x: rect.maxX, y: rect.midY),
                          control1: CGPoint(x: rect.midX + rect.width * 0.14, y: rect.minY - 4),
                          control2: CGPoint(x: rect.midX + rect.width * 0.34, y: rect.minY - 8))
            return path
        }
    }
}
