import SwiftData
import SwiftUI

/// Home: the live counter, what it has kept, the next milestone, and the craving card. After a
/// restart it offers Undo for a few seconds; that state lives here so it survives the swap from
/// the ended run to the new one.
struct CounterView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControl
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Attempt> { $0.endedAt == nil }, sort: \Attempt.startedAt, order: .reverse)
    private var current: [Attempt]
    @State private var restart: RestartUndo?
    @State private var undone = 0
    @State private var notice: Notice?

    var body: some View {
        Group {
            if let attempt = current.first(where: \.isLive) {
                CounterContent(attempt: attempt, onRestart: offerUndo)
            } else {
                EmptyTrail(
                    title: "Ready when you are",
                    message: "The counter starts the moment you say so. Every hour after that adds to your time and your money."
                )
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if restart != nil {
                RestartUndoBar(onUndo: undo)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.step, value: restart?.id)
        .task(id: restart?.id) { await expireUndo() }
        .noticeAlert($notice)
        .sensoryFeedback(.success, trigger: undone)
    }

    private func offerUndo(_ restart: RestartUndo) {
        self.restart = restart
    }

    private func undo() {
        guard let restart else { return }
        self.restart = nil
        // Both runs must still exist; "Delete counter data" may have removed them meanwhile.
        guard restart.ended.isLive, restart.started.isLive else { return }
        do {
            try CounterStore.undoSlip(ended: restart.ended, started: restart.started, in: context)
            undone += 1
        } catch {
            notice = Notice(title: "The restart was not undone", message: CounterStore.saveFailedMessage)
        }
    }

    private func expireUndo() async {
        guard restart != nil else { return }
        try? await Task.sleep(for: voiceOver || switchControl ? Motion.undoWindowAssistive : Motion.undoWindow)
        guard !Task.isCancelled else { return }
        restart = nil
    }
}
