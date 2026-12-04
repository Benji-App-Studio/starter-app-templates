import SwiftUI

/// An exercise's round badge: its muscle group's figure on a raised disc.
struct ExerciseIcon: View {
    let muscle: MuscleGroup
    var size: CGFloat = Theme.Size.exerciseIcon

    var body: some View {
        Image(systemName: muscle.symbol)
            .font(.system(size: size * Theme.Size.exerciseGlyphShare, weight: .semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: size, height: size)
            .background(Theme.raised, in: .circle)
            .overlay {
                Circle().strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
            }
            .accessibilityHidden(true)
    }
}
