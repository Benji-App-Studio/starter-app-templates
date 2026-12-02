import SwiftUI

struct BreathingStep: View {
    let clock: BreathingClock

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            BreathingCircle(clock: clock)
                .frame(maxWidth: Theme.Size.heroMax)
            Text("Round \(clock.round) of \(BreathingClock.rounds)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }
}
