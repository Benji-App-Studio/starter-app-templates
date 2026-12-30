import SwiftData
import SwiftUI

/// The daily check-in: main emotion (or indifferent), up to three finer words, why, confidence
/// (or prefer not to say), a summary. After the first one, an offer to remind you daily.
struct CheckInFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @State private var path = StepPath(CheckInStep.emotion)
    @State private var emotion: CheckInEmotion?
    @State private var indifferent = false
    @State private var details: [String] = []
    @State private var because = ""
    @State private var confidence: Confidence?
    @State private var prefersNot = false
    @State private var saved = 0

    var body: some View {
        page
            .stepPages(path)
            .sensoryFeedback(.success, trigger: saved)
            // The finer words belong to one emotion.
            .onChange(of: emotion) { details = [] }
    }


    @ViewBuilder private var page: some View {
        switch path.current {
        case .emotion:
            FlowPage(title: "Today…", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, leading: .close, onLeading: router.close,
                     canContinue: emotion != nil || indifferent, onContinue: { path.go(emotion == nil ? .because : .details) }) {
                FlowQuestion(text: "What is your main emotion?")
                EmotionRing(selection: $emotion, indifferent: $indifferent)
            }
        case .details:
            FlowPage(title: "More precisely…", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, onLeading: path.back, onContinue: { path.go(.because) }) {
                Text("Pick up to \(CheckInEmotion.maxDetails).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                ChipPicker(options: emotion?.details ?? [], selection: $details, limit: CheckInEmotion.maxDetails)
            }
        case .because:
            FlowPage(title: "Because…", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, onLeading: path.back, onContinue: { path.go(.confidence) }) {
                TextField("A few words, if you like", text: $because, axis: .vertical)
                    .lineLimit(2...5)
                    .font(Theme.Typeface.body)
                    .card(padding: Theme.Spacing.md)
                SuggestionChips(options: CheckInEmotion.becauseSuggestions, text: $because)
            }
        case .confidence:
            FlowPage(title: "My confidence", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, onLeading: path.back,
                     canContinue: confidence != nil || prefersNot, onContinue: { path.go(.summary) }) {
                FlowQuestion(text: "How confident are you about staying smoke-free today?")
                ConfidencePicker(selection: $confidence, prefersNot: $prefersNot)
            }
        case .summary:
            FlowPage(title: "Summary", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, onLeading: path.back, buttonTitle: "Save", onContinue: save) {
                CheckInSummary(emotion: emotion, details: details, because: because, confidence: confidence)
            }
        case .reminder:
            ReminderPrompt(onDone: router.finish)
        }
    }

    private func save() {
        context.insert(CheckIn(emotion: emotion?.rawValue, details: details,
                               because: because.trimmingCharacters(in: .whitespacesAndNewlines),
                               confidence: prefersNot ? nil : confidence?.rawValue))
        try? context.save()
        TrophyAwarder.award(.firstCheckIn, in: context, celebrations: celebrations)
        saved += 1
        if !model.reminderPromptShown && !model.reminder.enabled {
            model.reminderPromptShown = true
            path.end(on: .reminder)
        } else {
            router.finish()
        }
    }
}
