import SwiftData
import SwiftUI

/// "I feel like smoking" / "I overcame a craving": strength and mood, context, what you choose to
/// do, then encouragement and how strong it is now. Back pops one page.
struct CravingFlow: View {
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    let overcame: Bool
    @State private var path = StepPath(CravingStep.feeling)
    @State private var strength = Strength.start
    @State private var mood: CravingMood?
    @State private var situation: CravingContext?
    @State private var strategy: CravingStrategy?
    @State private var strengthAfter = 1
    @State private var saved = 0

    var body: some View {
        page
            .stepPages(path)
            .sensoryFeedback(.success, trigger: saved)
    }

    private var title: String { overcame ? "I overcame a craving" : "I feel like smoking" }

    @ViewBuilder private var page: some View {
        switch path.current {
        case .feeling:
            FlowPage(title: title, accent: Theme.mintInk, buttonTint: Theme.mint, buttonForeground: Theme.onMint, leading: .close, onLeading: router.close, onContinue: { path.go(.context) }) {
                CravingSky(strength: strength)
                StrengthSlider(question: overcame ? "How strong was your craving?" : "How strong is your craving?", value: $strength, tint: Theme.mintInk)
                MoodPicker(selection: $mood)
            }
        case .context:
            FlowPage(title: "What is the context?", accent: Theme.mintInk, buttonTint: Theme.mint, buttonForeground: Theme.onMint, onLeading: path.back, canContinue: situation != nil, onContinue: { path.go(.strategy) }) {
                LazyVStack(spacing: 0) {
                    ForEach(CravingContext.allCases) { item in
                        ListChoiceRow(title: item.title, symbol: item.symbol, tint: Theme.mintInk, isSelected: situation == item, isLast: item == CravingContext.allCases.last) { situation = item }
                    }
                }
                .padding(.horizontal, Theme.Spacing.md)
                .background(Theme.surface.raised, in: .rect(cornerRadius: Theme.Radius.card))
                .sensoryFeedback(.selection, trigger: situation)
            }
        case .strategy:
            FlowPage(title: overcame ? "What helped?" : "I choose an alternative", accent: Theme.mintInk, buttonTint: Theme.mint, buttonForeground: Theme.onMint, onLeading: path.back,
                     canContinue: strategy != nil, onContinue: toFeedback) {
                StrategyGrid(options: overcame ? CravingStrategy.allCases.filter(\.overcomes) : CravingStrategy.allCases, selection: $strategy)
            }
        case .feedback:
            FlowPage(title: strategy?.overcomes == false ? "Thanks for being honest" : "Awesome!", accent: Theme.mintInk, buttonTint: Theme.mint, buttonForeground: Theme.onMint,
                     onLeading: path.back, buttonTitle: strategy?.nextTitle(overcame: overcame) ?? "Done", onContinue: save) {
                CravingSky(strength: strengthAfter, from: strength)
                Text(strategy?.feedback ?? "")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                StrengthSlider(question: "And now, how strong is your craving?", value: $strengthAfter, tint: Theme.mintInk)
            }
        }
    }

    /// The second question starts at the first answer, so the sky clears as the slider goes down.
    private func toFeedback() {
        strengthAfter = overcame ? 1 : strength
        path.go(.feedback)
    }

    private func save() {
        let overcome = strategy?.overcomes ?? true
        context.insert(CravingLog(strength: strength, mood: mood?.rawValue, context: situation?.rawValue,
                                  strategy: strategy?.rawValue, strengthAfter: strengthAfter, overcome: overcome))
        try? context.save()
        if overcome {
            TrophyAwarder.award(.motivatedStrong, in: context, celebrations: celebrations)
        }
        saved += 1
        switch strategy {
        // The breathing itself comes next, unless the craving is already over.
        case .breathe where !overcame: router.goOn(to: .breathe)
        case .motivated where !overcame: router.goOn(to: .motivation)
        // Logged as a cigarette too, so the counter and the savings agree with the Diary.
        case .aware, .smoke: router.goOn(to: .smoked)
        default: router.finish()
        }
    }
}
