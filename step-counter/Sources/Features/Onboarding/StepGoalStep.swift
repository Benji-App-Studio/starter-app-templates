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
                    HStack(spacing: Theme.Spacing.sm) {
                        Text("\(suggested.formatted()) steps")
                            .font(Theme.Typeface.title3)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: Theme.Spacing.xs)
                        Label("Suggested", systemImage: "sparkles")
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.mint)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.mintSoft, in: .capsule)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.goalRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                    .overlay(selectionBorder(choice == .suggested))
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Suggested goal, \(suggested.formatted()) steps a day")
                .accessibilityAddTraits(choice == .suggested ? .isSelected : [])

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Button {
                        choice = .custom
                    } label: {
                        HStack {
                            Text("Custom goal")
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(Theme.ink)
                            Spacer(minLength: Theme.Spacing.xs)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(choice == .custom ? Theme.accent : Theme.muted)
                                .rotationEffect(.degrees(choice == .custom ? 90 : 0))
                        }
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(choice == .custom ? .isSelected : [])
                    if choice == .custom {
                        ValueStepper(value: customGoal.formatted(), unit: "steps a day",
                                     canDecrease: customGoal > range.lowerBound, canIncrease: customGoal < range.upperBound,
                                     decrease: { setCustom(customGoal - stepSize) },
                                     increase: { setCustom(customGoal + stepSize) })
                            .padding(Theme.Spacing.md)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay(selectionBorder(choice == .custom))
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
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
