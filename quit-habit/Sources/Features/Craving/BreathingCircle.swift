import SwiftUI

/// The app's one ambient motion, alive only while the craving screen is open: a disc that grows
/// over the 4 s in-breath, rests through the hold and shrinks over the 6 s out-breath. Under
/// Reduce Motion the disc stays still and only the halo's opacity changes with the phase.
struct BreathingCircle: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let clock: BreathingClock
    @State private var expanded = false

    /// The disc's size after the out-breath, as a share of the full circle.
    private static let restingScale = 0.58
    private static let haloRest = 0.4

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.accentWash, lineWidth: Theme.Stroke.node)
                .opacity(expanded ? 1 : Self.haloRest)
            Circle()
                .fill(Theme.accent)
                .padding(Theme.Spacing.md)
                .scaleEffect(reduceMotion || expanded ? 1 : Self.restingScale)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(clock.phase.label)
                    .font(Theme.Typeface.figure)
                    .contentTransition(.opacity)
                Text(clock.secondsLeft, format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .monospacedDigit()
                    .contentTransition(reduceMotion ? .opacity : .numericText(countsDown: true))
            }
            .foregroundStyle(Theme.onAccent)
            .animation(Motion.quick, value: clock.secondsLeft)
        }
        .aspectRatio(1, contentMode: .fit)
        .onChange(of: clock.phase, initial: true) { _, phase in
            breathe(into: phase)
        }
        // A light tap marks each phase change, so the minute can be followed with eyes closed.
        .sensoryFeedback(.impact(weight: .light), trigger: clock.phase)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(clock.phase.label)
        .accessibilityValue("\(clock.secondsLeft) seconds")
    }

    private func breathe(into phase: BreathPhase) {
        guard phase != .hold else { return }
        withAnimation(Motion.breath(seconds: phase.seconds)) {
            expanded = phase == .breatheIn
        }
    }
}
