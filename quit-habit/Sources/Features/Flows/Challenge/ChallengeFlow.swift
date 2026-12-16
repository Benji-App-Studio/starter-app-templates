import SwiftData
import SwiftUI

/// Set a challenge: budget or date, name, the amount or day, an icon, then a short plan (effort,
/// confidence, why it matters, the first step), a review card and Save. Wins "First challenge".
struct ChallengeFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var path: [ChallengeStep] = [.intro]
    @State private var kind: ChallengeKind?
    @State private var name = ""
    @State private var budget: Double?
    @State private var targetDate = Calendar.current.date(byAdding: .month, value: 1, to: .now) ?? .now
    @State private var symbol: String?
    @State private var effort: Int?
    @State private var confidence: Int?
    @State private var why = ""
    @State private var firstStep = ""
    @State private var saved = 0

    var body: some View {
        page
            .id(step)
            .transition(Motion.transition(reduceMotion: reduceMotion))
            .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: path)
            .sensoryFeedback(.success, trigger: saved)
    }

    private var step: ChallengeStep { path.last ?? .intro }
    private let accent = Theme.coral

    @ViewBuilder private var page: some View {
        switch step {
        case .intro:
            FlowPage(title: "Set a challenge", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, leading: .close, onLeading: router.close, buttonTitle: "Let's go", onContinue: { go(.kind) }) {
                Text("Give the money and the days you win back a purpose: something to save for, or a day to reach.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Art.exTarget.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
            }
        case .kind:
            FlowPage(title: "Budget or date?", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: kind != nil, onContinue: { go(.name) }) {
                ForEach(ChallengeKind.allCases) { item in
                    AnswerRow(title: "\(item.title): \(item.detail)", symbol: item.symbol, isSelected: kind == item) { kind = item }
                }
            }
        case .name:
            FlowPage(title: "Name your challenge", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: !trimmed(name).isEmpty, onContinue: { go(.target) }) {
                field("New bike, trip to Lisbon…", text: $name)
            }
        case .target:
            FlowPage(title: kind == .date ? "Which day?" : "How much will it cost?", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back,
                     canContinue: kind == .date || (budget ?? 0) > 0, onContinue: { go(.symbol) }) {
                if kind == .date {
                    DatePicker("Date", selection: $targetDate, in: Date.now..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(accent)
                } else {
                    TextField("Amount", value: $budget, format: .currency(code: model.profile.currencyCode))
                        .keyboardType(.decimalPad)
                        .font(Theme.Typeface.figure)
                        .card(padding: Theme.Spacing.sm)
                }
            }
        case .symbol:
            FlowPage(title: "Pick an icon", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: symbol != nil, onContinue: { go(.plan) }) {
                SymbolGrid(symbols: ChallengeScale.symbols, selection: $symbol, tint: accent)
            }
        case .plan:
            FlowPage(title: "Great job! Ready for the next step?", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, buttonTitle: "Continue", onContinue: { go(.effort) }) {
                ForEach(Array(["How much effort it takes", "How confident you are", "Why it matters and your first step"].enumerated()), id: \.offset) { index, text in
                    Label(text, systemImage: "\(index + 1).circle.fill")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                }
            }
        case .effort:
            scalePage("How much effort will it take?", options: ChallengeScale.effort, selection: $effort, next: .confidence)
        case .confidence:
            scalePage("How confident are you?", options: ChallengeScale.confidence, selection: $confidence, next: .why)
        case .why:
            FlowPage(title: "Why is it important to you?", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: !trimmed(why).isEmpty, onContinue: { go(.firstStep) }) {
                field("Because…", text: $why)
            }
        case .firstStep:
            FlowPage(title: "What is your first step?", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: !trimmed(firstStep).isEmpty, onContinue: { go(.review) }) {
                field("This week I will…", text: $firstStep)
            }
        case .review:
            FlowPage(title: "My challenge", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, buttonTitle: "Save my challenge", onContinue: save) {
                ChallengeReview(name: trimmed(name), symbol: symbol ?? "star", detail: detail, why: trimmed(why), firstStep: trimmed(firstStep))
            }
        case .done:
            FlowPage(title: "Well done, \(model.profile.displayName)!", accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.close) {
                Text("Your challenge is on your Progress page. Each smoke-free day moves it forward.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Art.pipCheer.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
            }
        }
    }

    private var detail: String {
        kind == .date
            ? "On \(targetDate.formatted(date: .long, time: .omitted))"
            : "Budget \(Currency.format(budget ?? 0, code: model.profile.currencyCode))"
    }

    private func scalePage(_ title: String, options: [String], selection: Binding<Int?>, next: ChallengeStep) -> some View {
        FlowPage(title: title, accent: accent, buttonTint: accent, buttonForeground: Theme.onCoral, onLeading: back, canContinue: selection.wrappedValue != nil, onContinue: { go(next) }) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                AnswerRow(title: option, isSelected: selection.wrappedValue == index) { selection.wrappedValue = index }
            }
        }
        .sensoryFeedback(.selection, trigger: selection.wrappedValue)
    }

    private func field(_ prompt: String, text: Binding<String>) -> some View {
        TextField(prompt, text: text, axis: .vertical)
            .lineLimit(1...4)
            .font(Theme.Typeface.body)
            .card(padding: Theme.Spacing.sm)
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func go(_ next: ChallengeStep) {
        path.append(next)
    }

    private func back() {
        path.removeLast()
    }

    private func save() {
        let kind = kind ?? .budget
        context.insert(Challenge(name: trimmed(name), kind: kind, budget: kind == .budget ? budget : nil,
                                 targetDate: kind == .date ? targetDate : nil, symbol: symbol ?? "star",
                                 effort: effort ?? 2, confidence: confidence ?? 2, why: trimmed(why), firstStep: trimmed(firstStep)))
        try? context.save()
        TrophyAwarder.award(.firstChallenge, in: context, celebrations: celebrations)
        saved += 1
        path.append(.done)
    }
}
