import SwiftData
import SwiftUI

/// Progress: perfect days in a row, the pegboard of the last two weeks, completion by week, the
/// headline numbers and each habit's last 30 days.
struct ProgressScreen: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Habit.createdAt) private var habits: [Habit]
    @State private var path: [Habit] = []
    @State private var editor: EditorTarget?

    private static let weeks = 8

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ScreenHeader(title: "Progress", subtitle: subtitle)
                    ProgressContent(
                        habits: habits,
                        weeks: Self.weeks,
                        onOpen: { path.append($0) },
                        onAdd: { editor = .new }
                    )
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .background(Theme.background)
            .scrollEdgeEffectStyle(.hard, for: .top)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Habit.self) { habit in
                HabitDetailView(habit: habit)
            }
        }
        .sheet(item: $editor) { target in
            HabitEditorView(target: target, defaultReminder: model.checkin.time)
        }
        .onChange(of: model.dataGeneration) {
            path.removeAll()
        }
    }

    private var subtitle: String? {
        guard !habits.isEmpty else { return nil }
        return "\(habits.count == 1 ? "1 habit" : "\(habits.count) habits"), last \(Self.weeks) weeks"
    }
}
