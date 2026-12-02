import SwiftData
import SwiftUI

/// Streaks and the week at the top, every saved fast below, the same shape whether or not anything
/// is saved. Tap a fast to edit or delete it (the running one opens its start time); a delete can
/// be undone for a few seconds.
struct HistoryView: View {
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @State private var editor: EditorTarget?
    @State private var deleted: DeletedFast?

    private static let undoWindow = Duration.seconds(6)

    private var active: Fast? { fasts.first { $0.isRunning } }
    private var finished: [Fast] { fasts.filter { !$0.isRunning } }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                HistoryList(
                    fasts: finished,
                    active: active,
                    goalHours: active?.goalHours ?? preferences.plan.fastHours,
                    now: timeline.date,
                    onSelect: edit,
                    onLog: logPastFast
                )
            }
            .safeAreaInset(edge: .bottom) {
                if let deleted {
                    UndoBar(deleted: deleted, onUndo: undo)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .animation(Motion.step, value: deleted)
            // A solid edge under the toolbar buttons, so rows never scroll beneath them.
            .scrollEdgeEffectStyle(.hard, for: .top)
            .task(id: deleted?.id) { await expireUndo() }
            .background(NightSky())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Log a past fast", systemImage: "plus", action: logPastFast)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
        .sheet(item: $editor) { target in
            FastEditorView(target: target, preferences: preferences, onDeleted: offerUndo)
        }
    }

    private func logPastFast() {
        editor = .new
    }

    private func edit(_ fast: Fast) {
        editor = .edit(fast)
    }

    private func offerUndo(_ fast: DeletedFast) {
        deleted = fast
    }

    private func undo() {
        guard let fast = deleted else { return }
        deleted = nil
        Task { await FastActions.restore(fast, context: context, preferences: preferences) }
    }

    private func expireUndo() async {
        guard deleted != nil else { return }
        try? await Task.sleep(for: Self.undoWindow)
        guard !Task.isCancelled else { return }
        deleted = nil
    }
}
