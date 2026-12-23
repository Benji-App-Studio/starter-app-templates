import SwiftData
import SwiftUI

/// "I feel like smoking" / "I overcame a craving": strength and mood, context, what you choose to
/// do, then encouragement and how strong it is now. Back pops one page.
struct CravingFlow: View {
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let overcame: Bool
    @State private var path: [CravingStep] = [.feeling]
    @State private var strength = Strength.start
    @State private var mood: CravingMood?
    @State private var situation: CravingContext?
    @State private var strategy: CravingStrategy?
    @State private var strengthAfter = 1
    @State private var saved = 0

    var body: some View {
        page
            .id(step)
            .transition(Motion.transition(reduceMotion: reduceMotion))
            .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: path)
            .sensoryFeedback(.success, trigger: saved)
    }

    private var step: CravingStep { path.last ?? .feeling }
    private var title: String { overcame ? "I overcame a craving" : "I feel like smoking" }

    @ViewBuilder private var page: some View {
        switch step {
        case .feeling:
            FlowPage(title: title, accent: Theme.mint, buttonTint: Theme.mint, buttonForeground: Theme.onMint, leading: .close, onLeading: router.close, onContinue: { go(.context) }) {
                StrengthSlider(question: overcame ? "How strong was your craving?" : "How strong is your craving?", value: $strength, tint: Theme.mint)
                MoodPicker(selection: $mood)
            }
        case .context:
            FlowPage(title: "What is the context?", accent: Theme.mint, buttonTint: Theme.mint, buttonForeground: Theme.onMint, onLeading: back, canContinue: situation != nil, onContinue: { go(.strategy) }) {
                LazyVStack(spacing: 0) {
                    ForEach(CravingContext.allCases) { item in
                        ListChoiceRow(title: item.title, symbol: item.symbol, tint: Theme.mintInk, isSelected: situation == item) { situation = item }
                    }
                }
                .sensoryFeedback(.selection, trigger: situation)
            }
        case .strategy:
            FlowPage(title: overcame ? "What helped?" : "I choose an alternative", accent: Theme.mint, buttonTint: Theme.mint, buttonForeground: Theme.onMint, onLeading: back,
                     canContinue: strategy != nil, onContinue: { go(.feedback) }) {
                StrategyGrid(options: overcame ? CravingStrategy.allCases.filter(\.overcomes) : CravingStrategy.allCases, selection: $strategy)
            }
        case .feedback:
            FlowPage(title: strategy?.overcomes == false ? "Thanks for being honest" : "Awesome!", accent: Theme.mint, buttonTint: Theme.mint, buttonForeground: Theme.onMint,
                     onLeading: back, buttonTitle: "Done", onContinue: save) {
                Text(strategy?.feedback ?? "")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                StrengthSlider(question: "And now, how strong is your craving?", value: $strengthAfter, tint: Theme.mint)
            }
        }
    }

    private func go(_ next: CravingStep) {
        path.append(next)
    }

    private func back() {
        path.removeLast()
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
        if strategy == .breathe {
            router.open(.breathe)
        } else {
            router.close()
        }
    }
}
