import SwiftData
import SwiftUI

/// "I breathe": the four exercises (Calm is free), one exercise's page, the guided session, Well done.
struct BreatheFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var path: [BreatheStep] = [.list]

    var body: some View {
        page
            .id(step)
            .transition(Motion.transition(reduceMotion: reduceMotion))
            .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: path)
            .sensoryFeedback(.success, trigger: path) { _, new in if case .done = new.last { true } else { false } }
    }

    private var step: BreatheStep { path.last ?? .list }

    @ViewBuilder private var page: some View {
        switch step {
        case .list:
            FlowPage(title: "I breathe", accent: Theme.mint, buttonTint: Theme.mint, buttonForeground: Theme.onMint, leading: .close, onLeading: router.close, buttonTitle: nil) {
                Text("Two minutes of guided breathing to ride out a craving.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(BreathingExercise.allCases) { exercise in
                        BreathingRow(exercise: exercise, isLocked: exercise.isPremium && !model.entitled) { pick(exercise) }
                    }
                }
            }
        case .detail(let exercise):
            BreathingDetail(exercise: exercise, onBack: back) { path.append(.session(exercise)) }
        case .session(let exercise):
            BreathingSession(exercise: exercise, onStop: back) { finish(exercise) }
        case .done(let exercise):
            FlowPage(title: "Well done!", accent: exercise.tint, leading: .close, onLeading: router.close, buttonTitle: "Done", onContinue: router.close) {
                Text("You gave the craving \(exercise.totalSeconds / 60) quiet minutes. Come back whenever you need it.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Art.duoCalm.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: Theme.Size.hero)
                    .accessibilityHidden(true)
            }
        }
    }

    private func pick(_ exercise: BreathingExercise) {
        if exercise.isPremium && !model.entitled {
            router.open(.paywall)
        } else {
            path.append(.detail(exercise))
        }
    }

    private func back() {
        path.removeLast()
    }

    private func finish(_ exercise: BreathingExercise) {
        context.insert(BreathSession(exercise: exercise, seconds: exercise.totalSeconds))
        try? context.save()
        TrophyAwarder.award(.firstBreath, in: context, celebrations: celebrations)
        path = [.list, .done(exercise)]
    }
}
