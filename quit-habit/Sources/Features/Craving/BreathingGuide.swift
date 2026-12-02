import SwiftUI

/// The breathing minute without motion, for Reduce Motion: the three phases as rows, the current one
/// raised on a surface, marked and counting down; the others quiet with their length.
struct BreathingGuide: View {
    let clock: BreathingClock

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ForEach(BreathPhase.allCases, id: \.self) { phase in
                BreathingGuideRow(phase: phase, isCurrent: phase == clock.phase, secondsLeft: clock.secondsLeft)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Breathing")
        .accessibilityValue(clock.phase.label)
    }
}
