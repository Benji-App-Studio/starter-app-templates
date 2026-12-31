import SwiftUI

/// Front and back figures filled by how rested each muscle is, the freshness key beside them, and a
/// READY TO TRAIN note naming the muscles that are fully back. Before the first workout the figures
/// stay plain and the note says what fills them.
struct RecoveryZoneCard: View {
    let freshness: [MuscleGroup: Double]
    let hasData: Bool

    var body: some View {
        let ready = RecoveryMath.ready(freshness)
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(FreshnessLevel.allCases, id: \.self) { level in
                        HStack(spacing: Theme.Spacing.xs) {
                            Circle()
                                .fill(hasData ? level.tint : Theme.bodyBase)
                                .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                            Text(level.title)
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                BodyMap { muscle in
                    hasData ? FreshnessLevel(freshness[muscle] ?? 1).tint : Theme.bodyBase
                }
                .frame(maxWidth: .infinity)
                .accessibilityLabel(mapLabel)
            }
            note(ready: ready)
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
        .animation(Motion.step, value: hasData)
    }

    @ViewBuilder
    private func note(ready: [MuscleGroup]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if hasData && !ready.isEmpty {
                Text("READY TO TRAIN")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.gold, in: .capsule)
            }
            Text(sentence(ready: ready))
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func sentence(ready: [MuscleGroup]) -> String {
        guard hasData else {
            return "Finish a workout and each muscle shows how rested it is, so you know what to train next."
        }
        if ready.count == MuscleGroup.allCases.count {
            return "Everything is fully recovered. Pick any session and go."
        }
        if ready.isEmpty {
            return "Everything is still recovering. A rest day counts as training too."
        }
        let names = ready.map { $0.rawValue.lowercased() }.formatted(.list(type: .and))
        let isOne = ready.count == 1 && !ready[0].isPluralWord
        return "Your \(names) \(isOne ? "is" : "are") fully recovered."
    }

    private var mapLabel: String {
        guard hasData else { return "Body map, no workouts yet" }
        return MuscleGroup.allCases
            .map { "\($0.rawValue) \(FreshnessLevel(freshness[$0] ?? 1).title.lowercased())" }
            .joined(separator: ", ")
    }
}
