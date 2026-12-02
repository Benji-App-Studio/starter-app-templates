import SwiftUI

/// The breathing minute: the circle, or under Reduce Motion the still, text-led guide. A light tap
/// marks each phase change so the minute can be followed with eyes closed, and VoiceOver hears the
/// phase once as it changes.
struct BreathingStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    let clock: BreathingClock

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Group {
                if reduceMotion {
                    BreathingGuide(clock: clock)
                } else {
                    BreathingCircle(clock: clock)
                }
            }
            .frame(maxWidth: Theme.Size.heroMax)
            Text("Round \(clock.round) of \(BreathingClock.rounds)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .sensoryFeedback(.impact(weight: .light), trigger: clock.phase)
        .onChange(of: clock.phase, initial: true) { _, phase in
            announce(phase)
        }
    }

    private func announce(_ phase: BreathPhase) {
        guard voiceOver else { return }
        AccessibilityNotification.Announcement("\(phase.label), \(phase.seconds) seconds").post()
    }
}
