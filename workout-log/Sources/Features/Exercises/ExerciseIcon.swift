import SwiftUI

/// An exercise's round badge: a 3D piece of the kit it uses (picked from its name) on a raised disc,
/// or its muscle group's figure when no kit fits (push-ups, planks, machines).
struct ExerciseIcon: View {
    let muscle: MuscleGroup
    var name = ""
    var size: CGFloat = Theme.Size.exerciseIcon

    var body: some View {
        Group {
            if let art = ExerciseIcon.art(for: name) {
                Image(art)
                    .resizable()
                    .scaledToFit()
                    .padding(size * Theme.Size.exerciseArtInset)
            } else {
                Image(systemName: muscle.symbol)
                    .font(.system(size: size * Theme.Size.exerciseGlyphShare, weight: .semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
        .frame(width: size, height: size)
        .background(Theme.raised, in: .circle)
        .overlay {
            Circle().strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
        }
        .accessibilityHidden(true)
    }

    /// Name words to kit art, first match wins, so "Dumbbell Bench Press" is a dumbbell, not a bar.
    private static let kit: [(words: [String], art: String)] = [
        (["dumbbell", "lateral raise", "arnold", "hammer", "rear delt", "chest fly", "biceps curl", "split squat"], "eq-dumbbell"),
        (["kettlebell", "swing"], "eq-kettlebell"),
        (["cable", "face pull", "pulldown", "pushdown"], "eq-cable"),
        (["pull-up", "chin-up", "hanging"], "eq-pull-up-bar"),
        (["skull", "preacher", "ez"], "eq-ez-bar"),
        (["band"], "eq-bands"),
        (["row machine", "rowing", "erg"], "eq-rower"),
        (["bike", "cycle"], "eq-bike"),
        (["treadmill", "running"], "eq-treadmill"),
        (["stair", "step-up"], "eq-stair"),
        (["dip", "hip thrust"], "eq-bench"),
        (["bench", "barbell", "squat", "deadlift", "overhead press", "good morning"], "eq-barbell"),
    ]

    static func art(for name: String) -> String? {
        let lower = name.lowercased()
        guard !lower.isEmpty else { return nil }
        return kit.first { $0.words.contains { lower.contains($0) } }?.art
    }
}
