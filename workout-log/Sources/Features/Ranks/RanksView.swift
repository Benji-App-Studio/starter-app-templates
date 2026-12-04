import SwiftData
import SwiftUI

/// Ranks: the header, then Your rank (placements, the overall crest, each exercise, rank over time),
/// the Bodygraph (muscle groups by tier, Pro) and the Calculator.
struct RanksView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var customExercises: [CustomExercise]
    @Query(sort: \BodyWeightEntry.date) private var weighIns: [BodyWeightEntry]
    @State private var section = RankSection.yourRank
    @State private var showsReminders = false

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let bodyweight = Bodyweight.current(weighIns, profile: model.profile)
        let finished = workouts.filter { $0.finishedAt != nil }
        let ranks = RankMath.exerciseRanks(in: finished, index: index, bodyweightKg: bodyweight)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                SegmentBar(items: RankSection.allCases.map { (value: $0, title: $0.title) }, selection: $section)
                Group {
                    switch section {
                    case .yourRank:
                        YourRankPane(
                            ranks: ranks, index: index, units: model.units,
                            history: RankHistory.points(in: finished, index: index, bodyweightKg: bodyweight)
                        ) {
                            navigator.tab = .workout
                        }
                    case .bodygraph:
                        BodygraphPane(muscleRanks: RankMath.muscleRanks(ranks, index: index), isLocked: !model.entitled) {
                            navigator.showsPaywall = true
                        }
                    case .calculator:
                        CalculatorPane(index: index, bodyweightKg: bodyweight, units: model.units)
                    }
                }
                .transition(.opacity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: section)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            AppHeader { showsReminders = true }
                .background(Theme.background)
        }
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .sensoryFeedback(.selection, trigger: section)
    }
}
