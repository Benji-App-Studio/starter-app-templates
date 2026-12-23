import SwiftUI

/// "Daily goal": today's ring after the session, and whether the goal is met or still going.
struct DailyGoalStep: View {
    let progress: Int
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var filled = false

    private var isMet: Bool { progress >= model.dailyGoal }

    var body: some View {
        WrapUpScaffold(title: "Daily goal") {
            ZStack {
                ProgressRing(
                    progress: filled ? Double(progress) / Double(max(model.dailyGoal, 1)) : 0,
                    tint: isMet ? Theme.forest : Theme.accent
                )
                VStack(spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text("\(progress)").foregroundStyle(isMet ? Theme.forest : Theme.accent)
                        Text("/\(model.dailyGoal)").foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.bigNumber)
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    Text(model.dailyUnit.noun)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                .padding(Theme.Spacing.xl)
            }
            .frame(width: Theme.Size.ring, height: Theme.Size.ring)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(progress) of \(model.dailyGoal) \(model.dailyUnit.noun) today")

            Text(isMet
                 ? "You reached today's goal. Well read!"
                 : "This goal is currently in progress. Read some more to complete it!")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
        .sensoryFeedback(.success, trigger: filled) { _, new in new && isMet }
        .onAppear { filled = true }
    }
}
