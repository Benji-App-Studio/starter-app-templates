import SwiftUI

/// "Your night": the timer as the big figure, how each answer shaped the mix, then the mix itself.
/// For the first 1.2 s the levels rise from zero to the plan's values while the button waits, so
/// the build shows the real numbers rather than a progress bar.
struct PlanStepView: View {
    let plan: NightPlan
    let onBuilt: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var numeralSize = Theme.Size.numeral
    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(plan.timerMinutes.map(String.init) ?? "∞")
                    .font(Theme.Typeface.numeral(numeralSize))
                    .monospacedDigit()
                    .numeralStyle()
                Text(plan.timerMinutes == nil ? "plays all night" : "minutes, then silence")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink.secondary)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(plan.reasons, id: \.self) { reason in
                    Label {
                        Text(reason)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "checkmark")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                    }
                }
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Your first mix")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                ForEach(plan.sounds, id: \.id) { entry in
                    PlanSoundRow(entry: entry, isRevealed: isRevealed)
                }
                HStack {
                    Label("Sleep timer", systemImage: "timer")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Text(NightFormat.timer(plan.timerMinutes))
                        .font(Theme.Typeface.callout)
                        .monospacedDigit()
                        .foregroundStyle(Theme.muted)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .task {
            withAnimation(Motion.build) { isRevealed = true }
            // Leaving the step cancels the wait; only a finished build releases the button.
            guard (try? await Task.sleep(for: .seconds(Motion.buildSeconds))) != nil else { return }
            onBuilt()
        }
    }
}
