import SwiftUI

/// Step 15: the plan is ready. The before/after value page: where you start, where regular training
/// aims to take you, with an honest note under it.
struct ReadyStep: View {
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn = false

    private var goalLabels: [String] {
        let picked = Set((model.answer("goal") ?? "").split(separator: ",").map(String.init))
        return OnboardingConfig.goal.options.filter { picked.contains($0.id) }.map { $0.label.lowercased() }
    }

    private var goalLine: String {
        let labels = goalLabels
        guard !labels.isEmpty else { return "Built around your goal: a stronger pelvic floor." }
        let noun = labels.count == 1 ? "goal" : "goals"
        return "Built around your \(noun): \(labels.formatted(.list(type: .and)))."
    }

    var body: some View {
        StepScaffold(buttonTitle: "Continue", onButton: onContinue) {
            StepHeader(title: "Your personal Kegel plan is ready!",
                       subtitle: goalLine, alignment: .center)
            HStack(spacing: 0) {
                column(art: "artBefore", title: "Before", filled: 1, tint: Theme.negative, label: "Low")
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onStage.opacity(0.6))
                    .accessibilityHidden(true)
                column(art: "artAfter", title: "After 12 weeks", filled: 3, tint: Theme.positive, label: "High")
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.stage, in: .rect(cornerRadius: Theme.Radius.card))
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
            InfoNote(text: "Pelvic floor strength reflects how well these muscles support your bladder, erections and control. Your plan starts gently and builds hold time as you level up.",
                     symbol: "figure.strengthtraining.traditional")
            Text("This is a goal to train toward, based on your answers. It is not a medical assessment or a promise of results.")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.faint)
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)?.delay(Motion.drawDelay)) { drawn = true }
        }
        .sensoryFeedback(.success, trigger: drawn)
    }

    private func column(art: String, title: String, filled: Int, tint: Color, label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Image(art)
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.stepArt * 0.9)
                .frame(maxWidth: .infinity)
                .clipShape(.rect(cornerRadius: Theme.Radius.row))
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onStage)
            StrengthBars(filled: filled, tint: tint, label: label, drawn: drawn)
        }
        .padding(Theme.Spacing.xs)
    }
}
