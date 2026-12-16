import SwiftUI

/// The head of an exercise card in a finished workout: icon, name and muscle; opens the exercise.
struct LoggedBlockHeader: View {
    let info: ExerciseInfo

    var body: some View {
        NavigationLink {
            ExerciseDetailView(exerciseID: info.id)
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                ExerciseIcon(muscle: info.muscle, name: info.name)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(info.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(info.muscle.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens this exercise: its rank, stats and history")
    }
}
