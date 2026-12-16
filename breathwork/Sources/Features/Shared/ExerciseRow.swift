import SwiftUI

/// A list row for an exercise: art thumbnail, name, pattern. Tapping plays; the heart saves.
struct ExerciseRow: View {
    let exercise: Exercise
    let action: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(decorative: exercise.category.art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(exercise.name)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(exercise.patternText)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityHint("Opens the exercise")
            FavoriteButton(id: exercise.id, tint: Theme.muted)
        }
        .padding(Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
