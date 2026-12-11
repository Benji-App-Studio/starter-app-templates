import SwiftUI

/// Progress before the first workout.
struct EmptyProgress: View {
    let partner: Partner
    let action: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            PartnerArt(partner: partner, pose: "ready")
                .frame(height: 180)
            Text("No workouts yet")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text("Finish your first workout and your streak, calendar and totals start here.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Button("Go to today's workout", action: action)
                .font(Theme.Typeface.callout.weight(.semibold))
                .frame(minHeight: Theme.Size.tapTarget)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
    }
}
