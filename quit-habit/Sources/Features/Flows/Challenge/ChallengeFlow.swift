import SwiftData
import SwiftUI

/// Set a challenge: budget or date, name, the amount or day, an icon, then a short plan (effort,
/// confidence, why it matters, the first step), a review card and Save. Wins "Challenge accepted".
/// An existing challenge opens on its first question, filled in.
struct ChallengeFlow: View {
    let editing: PersistentIdentifier?
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @State private var path: StepPath<ChallengeStep>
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

    init(editing: PersistentIdentifier?) {
        self.editing = editing
        _path = State(initialValue: StepPath(editing == nil ? .intro : .kind))
    }

    var body: some View {
        page
            .stepPages(path)
            .onAppear(perform: load)
            .sensoryFeedback(.success, trigger: saved)
    }

    private let accent = Theme.coralInk
    private let tint = Theme.coral
    private var existing: Challenge? { editing.flatMap { context.model(for: $0) as? Challenge } }

    @ViewBuilder private var page: some View {
        switch path.current {
        case .intro:
            FlowPage(title: "Set a challenge", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, leading: .close, onLeading: router.close, buttonTitle: "Let's go", onContinue: { path.go(.kind) }) {
                Text("Give the money and the days you win back a purpose: something to save for, or a day to reach.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Art.exTarget.image.resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: Theme.Size.hero).accessibilityHidden(true)
            }
        case .kind:
            FlowPage(title: "Budget or date?", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, leading: editing == nil ? .back : .close,
                     onLeading: editing == nil ? path.back : router.close, canContinue: kind != nil, onContinue: { path.go(.name) }) {
                ForEach(ChallengeKind.allCases) { item in
                    AnswerRow(title: "\(item.title): \(item.detail)", symbol: item.symbol, isSelected: kind == item) { kind = item }
                }
            }
        case .name:
            FlowPage(title: "Name your challenge", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, canContinue: !trimmed(name).isEmpty, onContinue: { path.go(.target) }) {
                FlowField(prompt: "New bike, trip to Lisbon…", text: $name)
            }
        case .target:
            FlowPage(title: kind == .date ? "Which day?" : "How much will it cost?", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back,
                     canContinue: kind == .date || (budget ?? 0) > 0, onContinue: { path.go(.symbol) }) {
                if kind == .date {
                    DatePicker("Date", selection: $targetDate, in: min(targetDate, .now)..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .tint(tint)
                        .card(padding: Theme.Spacing.sm)
                } else {
                    FlowAmountField(title: "Amount", amount: $budget, currencyCode: model.profile.currencyCode)
                }
            }
        case .symbol:
            FlowPage(title: "Pick an icon", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, canContinue: symbol != nil, onContinue: { path.go(editing == nil ? .plan : .effort) }) {
                SymbolGrid(symbols: ChallengeScale.symbols, selection: $symbol, tint: tint)
            }
        case .plan:
            FlowPage(title: "Great job! Ready for the next step?", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, buttonTitle: "Continue", onContinue: { path.go(.effort) }) {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(Array(["How much effort it takes", "How confident you are", "Why it matters and your first step"].enumerated()), id: \.offset) { index, text in
                        Label {
                            Text(text).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: "\(index + 1).circle.fill").foregroundStyle(tint)
                        }
                        .font(Theme.Typeface.label)
                    }
                }
                .card()
            }
        case .effort:
            scalePage("How much effort will it take?", options: ChallengeScale.effort, selection: $effort, next: .confidence)
        case .confidence:
            scalePage("How confident are you?", options: ChallengeScale.confidence, selection: $confidence, next: .why)
        case .why:
            FlowPage(title: "Why is it important to you?", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, canContinue: !trimmed(why).isEmpty, onContinue: { path.go(.firstStep) }) {
                FlowField(prompt: "Because…", text: $why)
            }
        case .firstStep:
            FlowPage(title: "What is your first step?", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, canContinue: !trimmed(firstStep).isEmpty, onContinue: { path.go(.review) }) {
                FlowField(prompt: "This week I will…", text: $firstStep)
            }
        case .review:
            FlowPage(title: "My challenge", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, buttonTitle: "Save my challenge", onContinue: save) {
                ChallengeReview(name: trimmed(name), symbol: symbol ?? "star", detail: detail, why: trimmed(why), firstStep: trimmed(firstStep))
            }
        case .done:
            FlowPage(title: "Well done, \(model.profile.displayName)!", accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.finish) {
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
        FlowPage(title: title, accent: accent, buttonTint: tint, buttonForeground: Theme.onCoral, onLeading: path.back, canContinue: selection.wrappedValue != nil, onContinue: { path.go(next) }) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    AnswerRow(title: option, isSelected: selection.wrappedValue == index) { selection.wrappedValue = index }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection.wrappedValue)
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func load() {
        guard name.isEmpty, let existing else { return }
        kind = existing.kindValue
        name = existing.name
        budget = existing.budget
        targetDate = existing.targetDate ?? targetDate
        symbol = existing.symbol
        effort = existing.effort
        confidence = existing.confidence
        why = existing.why
        firstStep = existing.firstStep
    }

    private func save() {
        let kind = kind ?? .budget
        let challenge = existing ?? Challenge(name: "", kind: kind, budget: nil, targetDate: nil, symbol: "star",
                                              effort: 2, confidence: 2, why: "", firstStep: "")
        challenge.name = trimmed(name)
        challenge.kind = kind.rawValue
        challenge.budget = kind == .budget ? budget : nil
        challenge.targetDate = kind == .date ? targetDate : nil
        challenge.symbol = symbol ?? challenge.symbol
        challenge.effort = effort ?? challenge.effort
        challenge.confidence = confidence ?? challenge.confidence
        challenge.why = trimmed(why)
        challenge.firstStep = trimmed(firstStep)
        if editing == nil { context.insert(challenge) }
        try? context.save()
        saved += 1
        guard editing == nil else { return router.finish() }
        TrophyAwarder.award(.firstChallenge, in: context, celebrations: celebrations)
        path.end(on: .done)
    }
}
