import SwiftData
import SwiftUI

/// The History tab: this week over a chart, today and the streak, then every session by day.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(FocusPreferences.self) private var preferences
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]
    /// Switches to the Focus tab from the empty state.
    let onSetDial: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    EmptyHistoryView(onSetDial: onSetDial)
                } else {
                    HistoryList(sessions: sessions, goal: preferences.dailyGoal, onDelete: delete)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .navigationTitle("History")
        }
    }

    private func delete(_ session: FocusSession) {
        withAnimation(Motion.quick) {
            context.delete(session)
        }
        try? context.save()
    }
}
