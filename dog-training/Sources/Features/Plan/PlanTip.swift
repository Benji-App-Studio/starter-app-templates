import SwiftUI

/// The first look at My plan: what the path is, with a button to put the tip away.
struct PlanTip: View {
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Mascot(pose: .reading, size: Theme.Size.thumb)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Let's start the journey!")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("This is your plan. It starts with short lessons, then practice. Tap the glowing step.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Got it", action: onDismiss)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .card()
    }
}
