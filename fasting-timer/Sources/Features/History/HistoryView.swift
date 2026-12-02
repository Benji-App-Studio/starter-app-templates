import SwiftData
import SwiftUI

/// Streaks and the week at the top, every saved fast below. Tap a fast to edit or delete it.
struct HistoryView: View {
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Fast.startedAt, order: .reverse) private var fasts: [Fast]
    @State private var editor: EditorTarget?

    private var active: Fast? { fasts.first { $0.isRunning } }
    private var finished: [Fast] { fasts.filter { !$0.isRunning } }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                if finished.isEmpty {
                    EmptyHistory(hasRunningFast: active != nil, onLog: logPastFast)
                } else {
                    HistoryList(
                        fasts: finished,
                        active: active,
                        goalHours: active?.goalHours ?? preferences.plan.fastHours,
                        now: timeline.date,
                        onSelect: edit
                    )
                }
            }
            .background(NightSky())
            .navigationTitle("History")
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
            FastEditorView(target: target, preferences: preferences)
        }
    }

    private func logPastFast() {
        editor = .new
    }

    private func edit(_ fast: Fast) {
        editor = .edit(fast)
    }
}
