import SwiftData
import SwiftUI

/// Everything before the app: the quiz, the price, the mealtimes and the first bite, at one table. Only the
/// words below the cloth change from page to page.
struct KitchenView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize
    @Query private var logs: [FoodLog]
    @State private var isTyping = false
    @State private var isForward = true

    init(today: Int) {
        _logs = Query(filter: #Predicate { $0.day == today })
    }

    private var step: QuizStep { QuizSteps.step(model.quizStep) ?? QuizSteps.all[0] }

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                KitchenHeader(scene: scene(in: proxy.size.height))
                    .overlay(alignment: .topLeading) { backButton }
                    .overlay(alignment: .top) { if model.funnel == .firstMeal, !textSize.isAccessibilitySize { week } }
                    .zIndex(1)
                ZStack {
                    switch model.funnel {
                    case .quiz:
                        QuizContent(step: step, isTyping: $isTyping, isForward: isForward, onNext: next)
                            .transition(Motion.laid(reduceMotion: reduceMotion))
                    case .paywall:
                        PaywallPage(lock: nil, closeTitle: "Not now", onClose: leavePrice)
                            .transition(Motion.laid(reduceMotion: reduceMotion))
                    case .offer:
                        OfferPage { model.funnel = .mealtimes }
                            .transition(Motion.laid(reduceMotion: reduceMotion))
                    case .mealtimes:
                        MealtimesPage { model.funnel = .firstMeal }
                            .transition(Motion.laid(reduceMotion: reduceMotion))
                    case .firstMeal, .app:
                        FirstBitePage(today: model.today, hasEaten: !logs.isEmpty)
                            .transition(Motion.laid(reduceMotion: reduceMotion))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            }
            .animation(Motion.reduced(Motion.table, reduceMotion), value: scene(in: proxy.size.height))
            .animation(Motion.reduced(Motion.table, reduceMotion), value: model.funnel)
        }
        .background { Theme.page.ignoresSafeArea() }
        .sensoryFeedback(.impact(weight: .light), trigger: model.quizStep)
    }

    @ViewBuilder private var backButton: some View {
        if model.funnel == .quiz, step.id != QuizSteps.all[0].id {
            RoundButton(title: isFirstChange ? "Cancel" : "Back", symbol: isFirstChange ? "xmark" : "chevron.left", action: back)
                .padding(.leading, Theme.Spacing.sm)
                .transition(.opacity)
        }
    }

    /// The top of the day page, already in its place.
    private var week: some View {
        let share = Double(logs.reduce(0) { $0 + $1.calories }) / Double(model.dailyTarget)
        return DayTop(day: model.today, today: model.today, streak: 0,
                      week: DayKey.week(of: model.today).map { ($0, $0 == model.today ? share : 0) }, onDay: { _ in })
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .transition(Motion.laid(reduceMotion: reduceMotion))
    }

    private var isFirstChange: Bool { model.isChangingAnswers && step.id == AppModel.firstChange }

    private func next() {
        isTyping = false
        guard let id = QuizNavigator.next(after: step.id, answers: model.answers) else { return finish() }
        isForward = true
        model.quizStep = id
    }

    private func back() {
        isTyping = false
        if isFirstChange { return model.cancelChanges() }
        guard let id = QuizNavigator.previous(before: step.id, answers: model.answers) else { return }
        isForward = false
        model.quizStep = id
    }

    /// The weight from the quiz is the first point of the weight curve.
    private func finish() {
        let latest = try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])).first
        if let kg = model.answers.weightKg, abs((latest?.kg ?? 0) - kg) > 0.05 {
            context.insert(WeightEntry(date: .now, kg: kg))
            try? context.save()
        }
        model.finishQuiz()
    }

    /// "Not now": the welcome price once, if the store has that product.
    private func leavePrice() {
        let isNew = !model.hasWelcomePrice && store.plan(.offer) != nil
        if isNew { model.hasWelcomePrice = true }
        model.funnel = isNew ? .offer : .mealtimes
    }

    // MARK: The table for each page

    private func scene(in height: CGFloat) -> KitchenScene {
        var scene = pageScene(in: height)
        // Typing and very large text need the room; the table gets small but stays.
        if isTyping {
            scene.height = 84
            scene.top = 0
        } else if textSize.isAccessibilitySize {
            scene.height = min(scene.height, 120)
            scene.top = 0
        }
        if scene.donut < 90 { scene.number = nil }
        return scene
    }

    private func pageScene(in height: CGFloat) -> KitchenScene {
        let goal = model.dailyTarget
        let eaten = logs.reduce(0) { $0 + $1.calories }
        switch model.funnel {
        case .quiz: return quizScene(in: height)
        case .paywall:
            return KitchenScene(height: height * 0.2, look: DonutLook(mix: model.sprinkles), mood: .point, berryAt: 0.84)
        case .offer:
            return KitchenScene(height: height * 0.34, look: DonutLook(mix: model.sprinkles), mood: .hug, berryAt: 0.1)
        case .mealtimes:
            return KitchenScene(height: height * 0.26, look: DonutLook(mix: model.sprinkles), mood: .wave, berryAt: 0.12)
        case .firstMeal, .app:
            return KitchenScene(height: DayTop.height + KitchenScene.dayPlate(in: height), top: DayTop.height, look: DonutLook(eaten: Double(eaten) / Double(goal), mix: model.sprinkles),
                                mood: eaten > 0 ? .cheer : .point, number: .left(eaten: eaten, goal: goal))
        }
    }

    private func quizScene(in height: CGFloat) -> KitchenScene {
        let progress = QuizNavigator.progress(at: step.id)
        if step.id == QuizSteps.all[0].id {
            return KitchenScene(height: height * 0.47, mood: .wave, berryAt: 0.1)
        }
        if step.id == "plan" {
            return KitchenScene(height: height * 0.37, look: DonutLook(mix: sprinkles), mood: step.mood, berryAt: 0.06,
                                number: .day(model.suggestedTarget))
        }
        // The donut is made on the way: dough, then icing around the ring, then sprinkles.
        // Long pages get more of the screen.
        let rows = QuizSteps.question(step, answers: model.answers)?.options.count ?? 5
        return KitchenScene(height: height * (rows > 5 ? 0.2 : rows > 4 ? 0.24 : 0.32), look: DonutLook(icing: progress, sprinkles: max(0, progress - 0.12), baked: min(1, 0.25 + progress), mix: sprinkles),
                            mood: step.mood, berryAt: progress)
    }

    private var sprinkles: SprinkleMix { model.sprinkles }
}
