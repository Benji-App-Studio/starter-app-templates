import SwiftUI

/// The card at the top of an exercise in the live log: its icon and name (opens the exercise), a menu
/// for sets, and the exercise's current rank, or a nudge to earn one.
struct ExerciseBlockHeader: View {
    let info: ExerciseInfo
    let group: ExerciseGroup
    let rank: ExerciseRank?
    let lastTime: [SetValues]
    let units: WeightUnit
    let onAddSet: () -> Void
    let onRemoveSet: () -> Void
    let onRemoveExercise: () -> Void
    @State private var removal: PendingRemoval?
    @State private var asks = false

    var body: some View {
        VStack(spacing: 0) {
            titleRow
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
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens this exercise: how to log it, its rank and history")

            Menu {
                Button("Add a set", systemImage: "plus", action: onAddSet)
                if group.sets.count > 1 {
                    Button("Remove last set", systemImage: "minus", action: removeLastSet)
                }
                Button("Remove exercise", systemImage: "trash", role: .destructive, action: removeExercise)
            } label: {
                Label("\(info.name) options", systemImage: "ellipsis")
                    .labelStyle(.iconOnly)
                    .font(Theme.Icon.bar)
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .confirmationDialog(removal?.title ?? "", isPresented: $asks, titleVisibility: .visible, presenting: removal) { pending in
                Button(pending.confirmTitle, role: .destructive) { confirm(pending) }
                Button("Keep it", role: .cancel) {}
            } message: { pending in
                Text(pending.message)
            }
            .sensoryFeedback(.warning, trigger: asks) { _, new in new }
        }
        .padding(.leading, Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xs)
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
                            .lineLimit(2)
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

    /// Removes at once when nothing checked would go; otherwise asks first.
    private func removeLastSet() {
        if group.sets.last?.completed == true { ask(.lastSet) } else { onRemoveSet() }
    }

    private func removeExercise() {
        if group.sets.contains(where: \.completed) { ask(.exercise) } else { onRemoveExercise() }
    }

    private func ask(_ kind: PendingRemoval.Kind) {
        removal = PendingRemoval(kind: kind, group: group, exerciseName: info.name)
        asks = true
    }

    private func confirm(_ pending: PendingRemoval) {
        switch pending.kind {
        case .exercise: onRemoveExercise()
        case .lastSet: onRemoveSet()
        }
    }

    private var lastLine: String {
        guard !lastTime.isEmpty else { return "\(info.muscle.rawValue), first time" }
        return "Last " + lastTime.map { Formats.set($0.weightKg, $0.reps, units) }.joined(separator: ", ")
    }
}
