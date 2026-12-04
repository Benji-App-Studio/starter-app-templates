import SwiftUI

struct GoalFlagVisual: View {
    let profile: Profile

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .flag, size: Theme.Size.heroArt)
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "calendar").foregroundStyle(Theme.accent)
                Text("Around \(BodyMath.goalDate(from: profile.startWeightKg, to: profile.targetKg).formatted(.dateTime.month(.wide).day()))")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
            }
            .card()
        }
    }
}
