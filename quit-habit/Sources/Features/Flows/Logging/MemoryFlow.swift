import SwiftData
import SwiftUI

/// "I write a memory": a few lines and, if you like, how you felt.
struct MemoryFlow: View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @State private var text = ""
    @State private var mood: CravingMood?
    @FocusState private var focused: Bool
    @State private var saved = 0

    var body: some View {
        FlowPage(title: "I write a memory", accent: Theme.coralInk, leading: .close, onLeading: router.close,
                 buttonTitle: "Save", canContinue: !trimmed.isEmpty, onContinue: save) {
            Text("A moment you want to remember: a win, a hard evening, something you noticed.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
            TextField("Today I…", text: $text, axis: .vertical)
                .lineLimit(5...12)
                .font(Theme.Typeface.body)
                .focused($focused)
                .card(padding: Theme.Spacing.md)
            MoodPicker(selection: $mood)
        }
        .focusAfterArrival($focused)
        .sensoryFeedback(.success, trigger: saved)
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func save() {
        context.insert(Memory(text: trimmed, mood: mood?.rawValue))
        try? context.save()
        saved += 1
        router.finish()
    }
}
