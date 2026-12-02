import SwiftData
import SwiftUI

/// One exercise over time: the heaviest set in record red, estimated max, sessions and sets, a line
/// of every session's top weight, and the log.
struct ExerciseDetailView: View {
    let exerciseID: String

    @Environment(AppModel.self) private var model
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var customExercises: [CustomExercise]

    private static let chartSessions = 12

    var body: some View {
        let info = ExerciseIndex(custom: customExercises).info(exerciseID)
        let sessions = RecordMath.sessions(of: exerciseID, in: workouts)
        let weighted = sessions.flatMap(\.sets).filter { $0.weightKg != nil && ($0.reps ?? 0) > 0 }
        let best = weighted.max { ($0.weightKg ?? 0) < ($1.weightKg ?? 0) }
        let oneRepMax = weighted.map { RecordMath.oneRepMax(weightKg: $0.weightKg ?? 0, reps: $0.reps ?? 0) }.max() ?? 0
        let totalSets = sessions.reduce(0) { $0 + $1.sets.count }
        let chartSessions = Array(sessions.reversed().suffix(Self.chartSessions))

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: info.name, subtitle: info.muscle.rawValue)
                    if sessions.isEmpty {
                        EmptyState(mark: .plates, title: "No sets yet", message: "Log this exercise in a workout and its best set, estimated max and every session show up here.")
                    } else {
                        HeroNumber(
                            value: best.map { Formats.weightValue($0.weightKg ?? 0, model.units) } ?? "–",
                            unit: model.units.rawValue,
                            caption: best.map { "Heaviest set, \(Formats.count($0.reps ?? 0, "rep"))" } ?? "No weighted sets",
                            tint: Theme.record
                        )
                        StatStrip {
                            StatCell(label: "Est. 1RM", value: oneRepMax > 0 ? Formats.weightValue(oneRepMax, model.units) : "–", unit: oneRepMax > 0 ? model.units.rawValue : nil)
                            StatCell(label: "Sessions", value: "\(sessions.count)")
                            StatCell(label: "Sets", value: "\(totalSets)")
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)

                if chartSessions.count > 1 {
                    Section {
                        TablePanel {
                            TopSetChart(sessions: chartSessions, units: model.units)
                                .padding(Theme.Spacing.md)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    } header: {
                        TableSectionHeader(title: "Top set per session, \(model.units.rawValue)")
                    }
                }

                if !sessions.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            TablePanel {
                                ForEach(sessions.enumerated(), id: \.element.id) { offset, session in
                                    if offset > 0 { TableDivider() }
                                    if let workout = workouts.first(where: { $0.persistentModelID == session.workoutID }) {
                                        NavigationLink(value: workout) {
                                            SessionLogRow(session: session, units: model.units)
                                        }
                                        .buttonStyle(PressStyle())
                                    }
                                }
                            }
                            Text("Weights in \(model.units.rawValue). Est. 1RM uses the Epley formula.")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    } header: {
                        TableSectionHeader(title: "Sessions")
                    }
                }
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}
