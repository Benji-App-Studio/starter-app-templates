import SwiftUI

/// "Your cycle today": the cycle as a coloured bar with a marker for today, the phase name and what
/// it means, and the PMS symptoms picked in onboarding when they are likely.
struct PhaseCard: View {
    let math: CycleMath
    let pmsSymptoms: [String]
    let onAddPeriod: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Your cycle today")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let phase = math.info(for: .now).phase, let day = math.cycleDay {
                PhaseBar(math: math, day: day)
                Label(phase.title, systemImage: "circle.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(phase.color)
                Text(phase.explanation)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if (phase == .luteal || phase == .period), !pmsSymptoms.isEmpty {
                    Text("Possible symptoms: \(pmsSymptoms.joined(separator: ", ")).")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.ink)
                        .padding(Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
                }
            } else {
                Text("Add the dates of your last period to see your phases and predictions.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Button("Add period dates", action: onAddPeriod)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.accentSoft, in: .capsule)
                    .buttonStyle(PressStyle())
            }
        }
        .card()
    }
}
