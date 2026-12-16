import SwiftUI

/// The first page after Finish: "Good hustle!", Kip cheering in falling confetti, and three tiles for
/// duration, XP and volume. Any records the session set sit underneath.
struct FinishHustlePage: View {
    let workout: Workout
    let index: ExerciseIndex
    let units: WeightUnit
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        let records = workout.orderedSets.filter(\.isPR)
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text("Good hustle!")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.onHero)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(workout.name) · \(Formats.relativeDate(workout.startedAt))")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.onHeroMuted)
                        .lineLimit(1)
                }
                .multilineTextAlignment(.center)
                .padding(.top, Theme.Spacing.section)

                Mascot(pose: .cheer, size: Theme.Size.mascotLarge, breathes: true)
                    .frame(maxWidth: .infinity)
                    .background { Confetti().frame(height: Theme.Size.mascotLarge * 1.6) }

                HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                    FinishStatCard(title: "Duration", symbol: "clock.fill",
                                   value: Formats.duration(workout.duration), tint: Theme.heroLilac)
                    FinishStatCard(title: "XP", symbol: "sparkle",
                                   value: "+\(ProgressMath.xp(for: workout))", tint: Theme.carbs)
                    FinishStatCard(title: "Volume", symbol: "scalemass.fill",
                                   value: "\(Formats.volume(workout.volumeKg, units)) \(units.rawValue)",
                                   tint: Theme.protein)
                }

                if !records.isEmpty {
                    RecordsPanel(sets: records, index: index, units: units)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared || reduceMotion ? 0 : Motion.rise)
        }
        .scrollIndicators(.hidden)
        .onAppear {
            withAnimation(reduceMotion ? Motion.quick : Motion.screen) { appeared = true }
        }
    }
}
