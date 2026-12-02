import SwiftUI

/// The app's one ambient motion, alive only while the craving screen is open: a disc that grows
/// over the 4 s in-breath, rests through the hold and shrinks over the 6 s out-breath. Under
/// Reduce Motion `BreathingStep` shows `BreathingGuide` instead.
struct BreathingCircle: View {
    let clock: BreathingClock
    @State private var expanded = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.accentWash, lineWidth: Theme.Stroke.node)
                .opacity(expanded ? 1 : Theme.Breath.haloRest)
            Circle()
                .fill(Theme.accent)
                .padding(Theme.Spacing.md)
                .scaleEffect(expanded ? 1 : Theme.Breath.restingScale)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(clock.phase.label)
                    .font(Theme.Typeface.figure)
                    .contentTransition(.opacity)
                Text(clock.secondsLeft, format: .number)
                    .font(Theme.Typeface.numeralSmall)
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
            }
            .foregroundStyle(Theme.onAccent)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.hero)
            .padding(.horizontal, Theme.Spacing.xl)
            .animation(Motion.quick, value: clock.secondsLeft)
        }
        .aspectRatio(1, contentMode: .fit)
        .onChange(of: clock.phase, initial: true) { _, phase in
            breathe(into: phase)
        }
        // The phase, not the countdown: VoiceOver hears each change once (see `BreathingStep`).
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Breathing")
        .accessibilityValue(clock.phase.label)
    }

    private func breathe(into phase: BreathPhase) {
        guard phase != .hold else { return }
        withAnimation(Motion.breath(seconds: phase.seconds)) {
            expanded = phase == .breatheIn
        }
    }
}
