import SwiftUI

/// The free tier's note on Today: the plan from onboarding is waiting behind Pro.
struct UpsellCard: View {
    let planTitle: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                // At accessibility sizes the words need the width more than the icon does.
                if !typeSize.isAccessibilitySize { icon }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Unlock your \(planTitle)")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("Five more workouts, rounds, and a plan that changes each session.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .card()
        }
        .buttonStyle(PressStyle())
    }

    private var icon: some View {
        Image(systemName: "lock.open.fill")
            .font(.title3)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(Theme.onAccent)
            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
            .background(Theme.accent, in: .circle)
            .accessibilityHidden(true)
    }
}
