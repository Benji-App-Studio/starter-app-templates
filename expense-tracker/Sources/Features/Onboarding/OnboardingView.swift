import SwiftData
import SwiftUI

/// The first run: an envelope opens, then five pages that fill the first envelopes. The pages lie next
/// to each other, and each answer is something the app uses from the first day.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var step = OnboardingStep.welcome
    @State private var forward = true
    @State private var run: FirstRun?

    var body: some View {
        ZStack {
            if let run {
                switch step {
                case .welcome: WelcomeStep { go(.rhythm) }.transition(strip)
                case .rhythm: page { RhythmStep(run: run) }
                case .amount: page { AmountStep(run: run) }
                case .envelopes: page { ChooseStep(run: run, categories: spending) }
                case .fill: page { FillStep(run: run, categories: spending) }
                case .goal: page { GoalStep(run: run) }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .top, spacing: 0) {
            if step != .welcome { top.transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity)) }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if step != .welcome, let run { bottom(run).transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .offset(y: 40))) }
        }
        .paperBackground()
        .onAppear {
            guard run == nil else { return }
            LedgerStore.seedIfNeeded(context)
            run = FirstRun(currency: model.currency)
        }
        .onChange(of: categories.count, initial: true) { run?.preselect(spending) }
        .onChange(of: run == nil) { run?.preselect(spending) }
        .sensoryFeedback(.selection, trigger: step) { _, _ in model.haptics }
    }

    private var spending: [Category] { categories.filter { $0.kind == .expense } }
    private var strip: AnyTransition { Motion.strip(forward: forward, reduceMotion: reduceMotion) }

    private func page(@ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .transition(strip)
    }

    private var top: some View {
        HStack {
            IconButton(symbol: "chevron.left", label: "Back") { if let previous = step.previous { go(previous) } }
            Spacer()
            TallyProgress(count: step.rawValue, total: OnboardingStep.allCases.count - 1)
            Spacer()
            Color.clear.frame(width: Theme.Size.hit, height: 1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xxs)
        .padding(.bottom, Theme.Spacing.xs)
        .headGround()
    }

    private func bottom(_ run: FirstRun) -> some View {
        VStack(spacing: 0) {
            PrimaryButton(title: step == .goal ? "Open my envelopes" : "Continue", isEnabled: canGoOn(run)) { next(run) }
            if step == .amount || step == .goal {
                QuietButton(title: step == .amount ? "I do not know it yet" : "No goal for now") {
                    if step == .amount { run.amountText = "" } else { run.goal = nil }
                    next(run)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xs)
        .ground()
    }

    private func canGoOn(_ run: FirstRun) -> Bool {
        switch step {
        case .welcome, .rhythm, .fill: true
        case .amount: run.pool > 0
        case .envelopes: !run.chosen.isEmpty
        case .goal: run.goal != nil && (Money.parse(run.goalText) ?? 0) > 0
        }
    }

    private func next(_ run: FirstRun) {
        guard let next = step.next else {
            run.finish(model: model, context: context, categories: spending)
            return
        }
        if next == .fill { run.prepareDrafts(spending) }
        go(next)
    }

    private func go(_ next: OnboardingStep) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        forward = next.rawValue > step.rawValue
        // The page that leaves has to know the direction before the change is animated.
        Task {
            withAnimation(Motion.unlessReduced(Motion.page, reduceMotion)) { step = next }
        }
    }
}

/// How far the first run is: strokes of a tally, the fifth goes across the other four.
struct TallyProgress: View {
    let count: Int
    let total: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            TallyShape().stroke(Theme.rule.opacity(1.4), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            TallyShape(count: Double(count)).stroke(Theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .animation(Motion.unlessReduced(.smooth(duration: 0.4).delay(0.15), reduceMotion), value: count)
        }
        .frame(width: 42, height: 22)
        .accessibilityElement()
        .accessibilityLabel("Step \(count) of \(total)")
    }
}
