import SwiftUI

/// The last page: the journal the answers add up to, written in line by line (about 1.5 s) while a
/// seed sprouts. The lines are the real settings the app will use, not a promise.
struct PlanPrompt: View {
    @Binding var isReady: Bool

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = 0

    var body: some View {
        let hour = DayKey.hour(JournalConfig.defaultReminderHour(forAnswer: model.answer("checkInTime")))
        let prompt = JournalConfig.prompt(forFocus: model.answer("focus"))
        let lines = [
            (symbol: "face.smiling", title: "One slide a day", detail: "Awful to great, and the page takes your color."),
            (symbol: "text.quote", title: "Your prompt", detail: prompt.planLine),
            (symbol: "bell", title: "Check-in at \(hour)", detail: "Turn the reminder on in Settings when you want it."),
            (symbol: "square.grid.3x3", title: "A year in pixels", detail: "Today becomes the first colored square."),
        ]
        let ready = revealed >= lines.count

        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            HStack(alignment: .center, spacing: Theme.Spacing.md) {
                OnboardingTitle(
                    title: ready ? "Your journal is ready" : "Putting your journal together",
                    detail: ready
                        ? "Check-ins at \(hour), your own prompt, and a seed that grows with every day you write."
                        : "Reading your answers."
                )
                StreakPlant(stage: ready ? .sprout : .seed)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(lines.enumerated(), id: \.offset) { index, line in
                    PlanLine(symbol: line.symbol, title: line.title, detail: line.detail)
                        .opacity(index < revealed ? 1 : 0)
                }
            }
        }
        .animation(Motion.step, value: revealed)
        .task { await build(count: lines.count) }
    }

    private func build(count: Int) async {
        guard !isReady else {
            revealed = count
            return
        }
        if reduceMotion {
            revealed = count
        } else {
            while revealed < count {
                try? await Task.sleep(for: Motion.planLineDelay)
                if Task.isCancelled { return }
                revealed += 1
            }
        }
        isReady = true
    }
}
