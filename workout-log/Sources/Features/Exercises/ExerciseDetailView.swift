import SwiftData
import SwiftUI

/// One exercise on four pages: About (muscles and how to log it), Rank (the eight-tier ladder at
/// your body weight), Stats (best set, estimated max, top-set line) and History (every session).
struct ExerciseDetailView: View {
    let exerciseID: String

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var customExercises: [CustomExercise]
    @Query private var weighIns: [BodyWeightEntry]
    @State private var segment: DetailSegment

    init(exerciseID: String, initialSegment: DetailSegment = .about) {
        self.exerciseID = exerciseID
        _segment = State(initialValue: initialSegment)
    }

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let info = index.info(exerciseID)
        let bodyweight = Bodyweight.current(weighIns, profile: model.profile)
        let sessions = RecordMath.sessions(of: exerciseID, in: workouts)

        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ScreenHeader(title: info.name, subtitle: info.muscle.rawValue)
                SegmentBar(items: DetailSegment.allCases.map { ($0, $0.rawValue) }, selection: $segment)
                ZStack(alignment: .top) {
                    switch segment {
                    case .about:
                        ExerciseAboutPane(info: info)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    case .rank:
                        ExerciseRankPane(
                            info: info,
                            rank: RankMath.exerciseRanks(in: workouts, index: index, bodyweightKg: bodyweight)[exerciseID],
                            bodyweightKg: bodyweight,
                            units: model.units
                        )
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    case .stats:
                        ExerciseStatsPane(sessions: sessions, units: model.units)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    case .history:
                        ExerciseHistoryPane(sessions: sessions, workouts: workouts, units: model.units)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    }
                }
                .animation(reduceMotion ? nil : Motion.step, value: segment)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}
