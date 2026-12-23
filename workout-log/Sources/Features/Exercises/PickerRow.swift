import SwiftUI

/// One exercise in the picker: its badge, name and muscle, its rank crest once ranked, and a round
/// check. Selected rows turn mint; exercises already in the list read "Added" and stay off.
struct PickerRow: View {
    let exercise: ExerciseInfo
    let rank: ExerciseRank?
    let isSelected: Bool
    let isAdded: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                ExerciseIcon(muscle: exercise.muscle, name: exercise.name)
                VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                    Text(exercise.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(isSelected ? Theme.select : Theme.ink)
                        .lineLimit(2)
                    Text(exercise.isCustom ? "\(exercise.muscle.rawValue), your exercise" : exercise.muscle.rawValue)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let rank {
                    RankCrest(tier: rank.tier)
                }
                if isAdded {
                    Text("Added")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                } else {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(Theme.Icon.large)
                        .foregroundStyle(isSelected ? Theme.select : Theme.hairline)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.row)
            .background(isSelected ? Theme.selectTint : .clear)
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .disabled(isAdded)
        .opacity(isAdded ? Theme.Opacity.disabled : 1)
        .accessibilityElement(children: .combine)
        .accessibilityValue(rank.map { "\($0.tier.title) rank" } ?? "Unranked")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
