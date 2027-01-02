import SwiftUI

/// A breath in a list: its name over its own folded strip. A tap puts it on the instrument.
struct ExerciseRow: View {
    let exercise: Exercise
    let action: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(exercise.name).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    PatternStrip(exercise: exercise).frame(height: 24)
                    Text(exercise.patternText.prefix(1).capitalized + exercise.patternText.dropFirst())
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.98))
            .accessibilityHint("Puts it on your concertina")
            FavoriteButton(id: exercise.id, name: exercise.name)
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}
