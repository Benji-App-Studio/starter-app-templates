import SwiftUI

/// The first page after Finish: "Good hustle!", Kip cheering in falling confetti, three tiles for
/// duration, XP and volume, the muscles the session worked and any records it set.
struct FinishHustlePage: View {
    let workout: Workout
    let index: ExerciseIndex
    let units: WeightUnit

    var body: some View {
        let records = workout.orderedSets.filter(\.isPR)
        let worked = Set(workout.completedSets.map { index.info($0.exerciseID).muscle })
        FilledPage {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg, from: 0) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text("Good hustle!")
                        .font(Theme.Typeface.masthead)
                        .foregroundStyle(Theme.onHero)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(workout.name) · \(Formats.relativeDate(workout.startedAt))")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onHeroMuted)
                        .lineLimit(2)
                }
                .multilineTextAlignment(.center)

                Mascot(pose: .cheer, size: Theme.Size.mascotLarge)
                    .frame(maxWidth: .infinity)
                    .background { Confetti().frame(height: Theme.Size.mascotLarge * 1.6) }

                HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                    FinishStatCard(title: "Duration", symbol: "clock.fill",
                                   value: Formats.duration(max(workout.duration, 60)), tint: Theme.heroLilac)
                    FinishStatCard(title: "XP", symbol: "sparkle",
                                   value: "+\(ProgressMath.xp(for: workout))", tint: Theme.carbs)
                    FinishStatCard(title: "Volume", symbol: "scalemass.fill",
                                   value: "\(Formats.volume(workout.volumeKg, units)) \(units.rawValue)",
                                   tint: Theme.protein)
                }

                WorkedMusclesCard(muscles: worked)

                if !records.isEmpty {
                    RecordsPanel(sets: records, index: index, units: units)
                }
            }
        }
    }
}
