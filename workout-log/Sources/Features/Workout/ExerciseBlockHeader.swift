import SwiftUI

/// The card at the top of an exercise in the live log: its icon and name (opens the exercise), a menu
/// for sets, the rest timer chip, and the exercise's current rank, or a nudge to earn one.
struct ExerciseBlockHeader: View {
    let info: ExerciseInfo
    let rank: ExerciseRank?
    let lastTime: [SetValues]
    let units: WeightUnit
    let restSeconds: Int
    let canRemoveSet: Bool
    let onRest: (Int) -> Void
    let onAddSet: () -> Void
    let onRemoveSet: () -> Void
    let onRemoveExercise: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            titleRow
            TableDivider()
            restRow
            TableDivider()
            rankRow
        }
        .cardBackground()
    }

    private var titleRow: some View {
        HStack(spacing: Theme.Spacing.sm) {
            NavigationLink {
                ExerciseDetailView(exerciseID: info.id, initialSegment: rank == nil ? .about : .rank)
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    ExerciseIcon(muscle: info.muscle, name: info.name)
                    VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                        Text(info.name)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                        Text(lastLine)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens this exercise: how to log it, its rank and history")

            Menu {
                Button("Add a set", systemImage: "plus", action: onAddSet)
                if canRemoveSet {
                    Button("Remove last set", systemImage: "minus", action: onRemoveSet)
                }
                Button("Remove exercise", systemImage: "trash", role: .destructive, action: onRemoveExercise)
            } label: {
                Label("\(info.name) options", systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
                    .font(Theme.Icon.bar)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
        }
        .padding(.leading, Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private var restRow: some View {
        Menu {
            Section("Rest after each set") {
                ForEach(TrainingOptions.restSeconds, id: \.self) { seconds in
                    if seconds == restSeconds {
                        Button(Formats.rest(seconds), systemImage: "checkmark") { onRest(seconds) }
                    } else {
                        Button(Formats.rest(seconds)) { onRest(seconds) }
                    }
                }
            }
        } label: {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "timer")
                    .font(Theme.Icon.row)
                    .foregroundStyle(Theme.muted)
                    .accessibilityHidden(true)
                Text("Rest timer")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                Text(Formats.rest(restSeconds))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "pencil")
                    .font(Theme.Icon.chevron)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .accessibilityLabel("Rest timer, \(Formats.rest(restSeconds))")
        .accessibilityHint("Changes how long you rest after each set")
    }

    @ViewBuilder private var rankRow: some View {
        Group {
            if let rank {
                HStack(spacing: Theme.Spacing.sm) {
                    RankCrest(tier: rank.tier, size: Theme.Size.rankSmall)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(rank.tier.next.map { "\(rank.tier.title) · next \($0.title)" } ?? "\(rank.tier.title) · top rank")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.label)
                        FillBar(value: rank.tier.next == nil ? 1 : rank.progress, tint: Theme.accent, height: Theme.Size.xxsBar)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rank \(rank.tier.title)")
            } else {
                Text("Log this exercise to get a rank!")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var lastLine: String {
        guard !lastTime.isEmpty else { return "\(info.muscle.rawValue), first time" }
        return "Last " + lastTime.map { Formats.set($0.weightKg, $0.reps, units) }.joined(separator: ", ")
    }
}
