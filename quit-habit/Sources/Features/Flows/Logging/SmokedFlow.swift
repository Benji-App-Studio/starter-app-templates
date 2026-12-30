import SwiftData
import SwiftUI

/// "I smoked": how many, a note, then keep the counter running or start it again (with Undo).
struct SmokedFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @State private var count = 1
    @State private var note = ""
    @State private var restarts = false
    @State private var saved = 0

    var body: some View {
        FlowPage(title: "I smoked", accent: Theme.lilac, leading: .close, onLeading: router.close, buttonTitle: "Save", onContinue: save) {
            Text("It happens to almost everyone who quits. Logging it keeps your numbers honest and shows you what to watch for.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                FlowQuestion(text: "How many cigarettes?")
                Stepper(value: $count, in: 1...40) {
                    Text("\(count)")
                        .font(Theme.Typeface.figure)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                }
                .card(padding: Theme.Spacing.sm)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                FlowQuestion(text: "What happened?")
                TextField("Optional note", text: $note, axis: .vertical)
                    .lineLimit(2...5)
                    .font(Theme.Typeface.body)
                    .card(padding: Theme.Spacing.md)
            }
            if model.profile.quitDate != nil {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    FlowQuestion(text: "Your counter")
                    AnswerRow(title: "Keep my quit date", symbol: "calendar", isSelected: !restarts) { restarts = false }
                    AnswerRow(title: "Start my counter again now", symbol: "arrow.counterclockwise", isSelected: restarts) { restarts = true }
                }
                .sensoryFeedback(.selection, trigger: restarts)
            }
        }
        .sensoryFeedback(.success, trigger: saved)
    }

    private func save() {
        let now = Date.now
        let previous = model.profile.quitDate
        context.insert(Slip(date: now, count: count, note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                            restarted: restarts, previousQuitDate: previous))
        try? context.save()
        if restarts {
            model.profile.quitDate = now
            router.pendingUndo = SlipUndo(previousQuitDate: previous, slipDate: now)
        }
        saved += 1
        router.finish()
    }
}
