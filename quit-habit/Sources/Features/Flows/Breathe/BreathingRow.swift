import SwiftUI

struct BreathingRow: View {
    let exercise: BreathingExercise
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: exercise.symbol)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(exercise.tint)
                    .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                    .background(exercise.tint.opacity(0.16), in: .circle)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(exercise.title)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                    Text(exercise.subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isLocked { LockBadge() } else {
                    Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                }
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint(isLocked ? "Premium" : "")
    }
}
