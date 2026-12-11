import SwiftUI

/// "Pick your streak goal!": shown once, after the first wrap-up. Tapping the picked card again
/// clears it; Continue needs a pick.
struct StreakGoalStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var picked: Int?

    private let options: [OnboardingOption] = [
        OnboardingOption(id: "3", title: "3 days", subtitle: "Dipping your toes"),
        OnboardingOption(id: "7", title: "7 days", subtitle: "Just getting started"),
        OnboardingOption(id: "14", title: "14 days", subtitle: "Not too shabby"),
        OnboardingOption(id: "30", title: "30 days", subtitle: "Reading habit secured"),
    ]

    var body: some View {
        WrapUpScaffold(title: "Pick your streak goal!") {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: picked == Int(option.id)) {
                        picked = picked == Int(option.id) ? nil : Int(option.id)
                    }
                }
            }
            HStack(spacing: Theme.Spacing.sm) {
                Mascot(pose: .desk, size: Theme.Size.smallArt)
                Text("A streak is the easiest way to make reading a daily thing.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: picked != nil) {
                model.streakGoal = picked
                onNext()
            }
        }
        .sensoryFeedback(.selection, trigger: picked)
    }
}
