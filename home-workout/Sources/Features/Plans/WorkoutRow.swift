import SwiftUI

struct WorkoutRow: View {
    let workout: Workout
    let isLocked: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            if !typeSize.isAccessibilitySize {
                icon
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(workout.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text("\(workout.exercises.count == 1 ? "1 move" : "\(workout.exercises.count) moves"). \(workout.summary)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
            if isLocked {
                Image(systemName: "lock.fill").foregroundStyle(Theme.muted).accessibilityLabel("Pro")
            }
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }

    private var icon: some View {
        Image(systemName: workout.symbol)
            .font(.body.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .foregroundStyle(Theme.accent)
            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
            .background(Theme.accentSoft, in: .circle)
            .accessibilityHidden(true)
    }
}
