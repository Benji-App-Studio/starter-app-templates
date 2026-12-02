import SwiftUI

/// The pinned head of an exercise in the live table: its name and last session, its best weight in
/// red, and a menu for adding or removing sets.
struct ExerciseBlockHeader: View {
    let info: ExerciseInfo
    let lastTime: [SetValues]
    let bestKg: Double?
    let units: WeightUnit
    let canRemoveSet: Bool
    let onAddSet: () -> Void
    let onRemoveSet: () -> Void
    let onRemoveExercise: () -> Void

    private var lastLine: String {
        guard !lastTime.isEmpty else { return "\(info.muscle.rawValue), first time" }
        return "Last time " + lastTime.map { Formats.set($0.weightKg, $0.reps, units) }.joined(separator: ", ")
    }

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            NavigationLink(value: ExerciseRoute(exerciseID: info.id)) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(info.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(lastLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens this exercise's history")

            if let bestKg {
                VStack(alignment: .trailing, spacing: Theme.Spacing.xxs) {
                    Text("Best")
                        .font(Theme.Typeface.column)
                        .foregroundStyle(Theme.muted)
                    Text(Formats.weight(bestKg, units))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.record)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
            }

            Menu {
                Button("Add a set", systemImage: "plus", action: onAddSet)
                if canRemoveSet {
                    Button("Remove last set", systemImage: "minus", action: onRemoveSet)
                }
                Button("Remove exercise", systemImage: "trash", role: .destructive, action: onRemoveExercise)
            } label: {
                Label("\(info.name) options", systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.background)
    }
}
