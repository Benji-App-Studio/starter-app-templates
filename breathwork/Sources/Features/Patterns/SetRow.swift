import SwiftUI

/// A set in a list: its name, and the strips of its breaths one after another, as long as they take.
struct SetRow: View {
    let routine: Routine
    let action: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(routine.name).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(Formats.minutes(routine.minutes)).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
                    }
                    HStack(spacing: 3) {
                        ForEach(Array(routine.parts.enumerated()), id: \.offset) { _, part in
                            if let exercise = Catalog.exercise(part.exerciseID) {
                                PatternStrip(exercise: exercise, second: 4).frame(height: 24)
                            }
                        }
                    }
                    Text(routine.blurb).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.98))
            .accessibilityHint("Puts it on your concertina")
            FavoriteButton(id: routine.id, name: routine.name)
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}
