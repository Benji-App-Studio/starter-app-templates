import SwiftData
import SwiftUI

/// Suggested goal or a custom one, picked as two cards.
struct StepGoalStep: View {
    @Environment(Profile.self) private var profile
    @Query private var days: [DayActivity]
    @Binding var choice: GoalChoice
    @Binding var customGoal: Int

    private var recentAverage: Int { ActivityIndex(days: days).recentAverage(days: 7) }
    private var suggested: Int { ActivityMath.suggestedGoal(for: profile.mainGoal, recentAverage: recentAverage) }
    private var range: ClosedRange<Int> { Profile.Defaults.stepGoalRange }
    private var stepSize: Int { Profile.Defaults.stepGoalStep }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "Set your daily goal", detail: averageLine)
                Button {
                    choice = .suggested
                    profile.stepGoal = suggested
                } label: {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Label("Suggested for you", systemImage: "sparkles")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.accent)
                        Text(suggested.formatted())
                            .font(Theme.Typeface.display)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                        Text("steps a day")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.lg)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .overlay(selectionBorder(choice == .suggested))
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(choice == .suggested ? .isSelected : [])

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Label("Custom goal", systemImage: "slider.horizontal.3")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(choice == .custom ? Theme.accent : Theme.secondary)
                    ValueStepper(value: customGoal.formatted(), unit: "steps a day",
                                 canDecrease: customGoal > range.lowerBound, canIncrease: customGoal < range.upperBound,
                                 decrease: { setCustom(customGoal - stepSize) },
                                 increase: { setCustom(customGoal + stepSize) })
                }
                .padding(Theme.Spacing.lg)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay(selectionBorder(choice == .custom))
                .contentShape(.rect)
                .onTapGesture { choice = .custom }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .animation(Motion.quick, value: choice)
        .sensoryFeedback(.selection, trigger: choice)
        .sensoryFeedback(.increase, trigger: customGoal)
        .onAppear {
            if choice == .suggested { profile.stepGoal = suggested }
        }
    }

    private var averageLine: String {
        recentAverage > 0
            ? "Your recent daily average is \(recentAverage.formatted()) steps."
            : "Pick a number you can reach most days. You can change it anytime."
    }

    private func setCustom(_ value: Int) {
        withAnimation(Motion.quick) {
            customGoal = min(range.upperBound, max(range.lowerBound, value))
        }
        choice = .custom
    }

    private func selectionBorder(_ selected: Bool) -> some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card)
            .strokeBorder(selected ? Theme.accent : Theme.hairline, lineWidth: selected ? 2 : 1)
    }
}
