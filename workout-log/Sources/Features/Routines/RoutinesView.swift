import SwiftData
import SwiftUI

/// Saved routines: the one up next with a Start button, then the full table. New and edit open the
/// routine editor.
struct RoutinesView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\Routine.order), SortDescriptor(\Routine.createdAt)]) private var routines: [Routine]
    @State private var path: [RoutineRoute] = []
    @State private var pending: PendingStart?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        ScreenHeader(title: "Routines", subtitle: routines.isEmpty ? nil : "\(routines.count) saved") {
                            Button("New routine", systemImage: "plus") { path.append(.new) }
                                .labelStyle(.iconOnly)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .contentShape(.rect)
                        }
                        if routines.isEmpty {
                            EmptyState(
                                mark: .rack,
                                title: "No routines yet",
                                message: "A routine is the list of exercises and sets you repeat. Build your first one.",
                                actionTitle: "New routine"
                            ) { path.append(.new) }
                        } else if let next = UpNext.pick(routines) {
                            UpNextPanel(routine: next) { pending = navigator.begin(next, in: context) }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)

                    if !routines.isEmpty {
                        Section {
                            TablePanel {
                                ForEach(routines.enumerated(), id: \.element.id) { offset, routine in
                                    if offset > 0 { TableDivider() }
                                    NavigationLink(value: RoutineRoute.edit(routine)) {
                                        RoutineRow(routine: routine)
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                            .padding(.horizontal, Theme.Spacing.gutter)
                        } header: {
                            TableSectionHeader(title: "All routines")
                        }
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
            }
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
