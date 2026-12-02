import SwiftData
import SwiftUI

/// The History tab: this week over a chart, today and the streak, then every session by day.
/// A deleted session can be put back for a few seconds.
struct HistoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(FocusPreferences.self) private var preferences
    @Query(sort: \FocusSession.endedAt, order: .reverse) private var sessions: [FocusSession]
    @State private var lastDeleted: DeletedSession?
    @State private var notice: Notice?
    /// Switches to the Focus tab from the empty states.
    let onSetDial: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    EmptyHistoryView(onSetDial: onSetDial)
                } else {
                    HistoryList(sessions: sessions, goal: preferences.dailyGoal, onDelete: delete, onSetDial: onSetDial)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) {
                if let lastDeleted {
                    UndoBar(deleted: lastDeleted, onUndo: undo)
                        .transition(.opacity)
                }
            }
            .animation(Motion.step, value: lastDeleted)
            .task(id: lastDeleted?.id) {
                guard lastDeleted != nil else { return }
                try? await Task.sleep(for: Motion.undoWindow)
                guard !Task.isCancelled else { return }
                lastDeleted = nil
            }
            .navigationTitle("History")
            .noticeAlert($notice)
        }
    }

    private func delete(_ session: FocusSession) {
        let copy = DeletedSession(session)
        withAnimation(Motion.quick) {
            context.delete(session)
        }
        do {
            try context.save()
            lastDeleted = copy
            AccessibilityNotification.Announcement("Session deleted. Undo is at the bottom of the screen.").post()
        } catch {
            context.rollback()
            notice = Notice(
                title: "Session not deleted",
                message: "Your iPhone could not update your history. Try again in a moment."
            )
        }
    }

    private func undo() {
        guard let lastDeleted else { return }
        self.lastDeleted = nil
        withAnimation(Motion.quick) {
            context.insert(lastDeleted.restored())
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            self.lastDeleted = lastDeleted
            notice = Notice(
                title: "Session not restored",
                message: "Your iPhone could not save it back. Free up some storage, then tap Undo again."
            )
        }
    }
}
