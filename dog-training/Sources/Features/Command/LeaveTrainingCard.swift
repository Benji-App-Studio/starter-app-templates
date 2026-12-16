import SwiftUI

/// "Stop training?" on a centred card: keep going (the primary), finish and save, or leave.
struct LeaveTrainingCard: View {
    let onKeep: () -> Void
    let onFinish: () -> Void
    let onLeave: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .stay, size: Theme.Size.cardArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text("Stop training?")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Short sessions count too. Finish to save the time and tries so far.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: "Keep training", action: onKeep)
                PrimaryButton(title: "Finish and save", fill: Theme.surface, ink: Theme.ink, action: onFinish)
                Button("Leave without saving", role: .destructive, action: onLeave)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.danger)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
            .padding(.top, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity)
    }
}
