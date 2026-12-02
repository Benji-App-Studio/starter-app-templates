import SwiftUI

/// The pinned head of an exercise in a finished workout; opens the exercise's history.
struct LoggedBlockHeader: View {
    let info: ExerciseInfo

    var body: some View {
        NavigationLink(value: ExerciseRoute(exerciseID: info.id)) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(info.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(info.muscle.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Opens this exercise's history")
    }
}
