import SwiftUI

/// What the session trained: the names beside the body map, where the muscles fill with colour.
struct WorkedMusclesCard: View {
    let muscles: Set<MuscleGroup>

    var body: some View {
        let names = MuscleGroup.allCases.filter(muscles.contains)
        AdaptiveRow {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("You trained")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                ForEach(names) { muscle in
                    Label(muscle.rawValue, systemImage: "checkmark.circle.fill")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } trailing: {
            BodyMap(height: Theme.Size.workedMap) { muscles.contains($0) ? Theme.accent : Theme.bodyBase }
                .accessibilityHidden(true)
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }
}
