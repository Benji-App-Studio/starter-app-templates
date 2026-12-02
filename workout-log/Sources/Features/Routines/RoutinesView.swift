import SwiftData
import SwiftUI

/// Saved routines: the program card for the one up next (every exercise, target sets, last time's
/// top set, Start), then the full table with each routine's set blocks. New and edit open the
/// routine editor; with no routines the table keeps its place with one add row.
struct RoutinesView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @Query(sort: \Workout.startedAt) private var workouts: [Workout]
    @Query private var customExercises: [CustomExercise]
    @State private var path: [RoutineRoute] = []
    @State private var pending: PendingStart?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        ScreenHeader(title: "Routines", subtitle: routines.isEmpty ? "None saved" : "\(routines.count) saved", masthead: true) {
                            Button("New routine", systemImage: "plus") { path.append(.new) }
                                .labelStyle(.iconOnly)
                                .font(Theme.Icon.large)
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .contentShape(.rect)
                        }
                        if let next = UpNext.pick(routines) {
                            UpNextPanel(
                                routine: next,
                                lines: ProgramLine.lines(for: next, index: ExerciseIndex(custom: customExercises), workouts: workouts),
                                units: model.units
                            ) { pending = navigator.begin(next, in: context) }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)

                    Section {
                        Group {
                            if routines.isEmpty {
                                AddRow(title: "New routine", detail: "The exercises and sets you repeat each session") {
                                    path.append(.new)
                                }
                            } else {
                                TablePanel {
                                    ForEach(routines.enumerated(), id: \.element.id) { offset, routine in
                                        if offset > 0 { TableDivider() }
                                        NavigationLink(value: RoutineRoute.edit(routine)) {
                                            RoutineRow(routine: routine)
                                        }
                                        .buttonStyle(PressStyle())
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                    } header: {
                        TableSectionHeader(title: "All routines")
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollEdgeEffectStyle(.hard, for: .top)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: RoutineRoute.self) { route in
                switch route {
                case .new: RoutineEditorView(routine: nil)
                case .edit(let routine): RoutineEditorView(routine: routine)
                }
            }
        }
        .task { StarterSeeder.seedIfNeeded(model: model, in: context) }
        .startWorkoutAlert($pending)
        .onChange(of: model.dataGeneration) { path.removeAll() }
    }
}
