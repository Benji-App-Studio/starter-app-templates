import SwiftData
import SwiftUI

/// The welcome checklist: five steps, each with the button that does it (reminders, avatar, a first
/// meal, a first workout), and the reward bar at the bottom. Once every step is done, Claim pays the
/// bonus and the Getting Started card retires.
struct WelcomeQuestSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    @Query private var workouts: [Workout]
    @Query private var meals: [Meal]
    @State private var showsReminders = false
    @State private var showsAvatar = false

    var body: some View {
        let steps = QuestMath.welcome(workouts: workouts, meals: meals, remindersOn: model.remindersOn,
                                      avatarPicked: model.answer(ProfileKey.avatar) != nil)
        let current = steps.first { !$0.isComplete }?.id
        let done = steps.count(where: \.isComplete)
        let fraction = steps.isEmpty ? 0 : Double(done) / Double(steps.count)
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(steps.enumerated(), id: \.element.id) { offset, step in
                        if offset > 0 { TableDivider() }
                        WelcomeStepRow(quest: step, isCurrent: step.id == current, action: action(for: step.id))
                    }
                }
                .background(Theme.surface)
                .animation(Motion.step, value: done)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                footer(fraction: fraction, isComplete: done == steps.count)
            }
            .navigationTitle("Welcome quest")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                    .accessibilityLabel("Close")
                }
            }
        }
        .sheet(isPresented: $showsReminders) { RemindersSheet() }
        .sheet(isPresented: $showsAvatar) { AvatarPicker() }
    }

    private func footer(fraction: Double, isComplete: Bool) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(isComplete
                 ? "All done. Claim \(QuestMath.welcomeCoins) coins and \(QuestMath.welcomeXP) XP."
                 : "Finish every step for \(QuestMath.welcomeCoins) coins and \(QuestMath.welcomeXP) XP.")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
            HStack(spacing: Theme.Spacing.sm) {
                Text(fraction, format: .percent.precision(.fractionLength(0)))
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                FillBar(value: fraction, tint: Theme.success, height: Theme.Size.xpBar)
                Image(systemName: "gift.fill")
                    .font(Theme.Icon.large)
                    .foregroundStyle(isComplete ? Theme.gold : Theme.muted)
                    .accessibilityHidden(true)
            }
            if isComplete {
                PrimaryButton(title: "Claim reward", systemImage: "gift.fill") {
                    model.claim(QuestMath.welcomeRewardID, coins: QuestMath.welcomeCoins, xp: QuestMath.welcomeXP)
                    dismiss()
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface)
        .animation(Motion.step, value: isComplete)
    }

    private func action(for id: String) -> (() -> Void)? {
        switch id {
        case "welcome-reminders": { showsReminders = true }
        case "welcome-avatar": { showsAvatar = true }
        case "welcome-meal": { leave(for: .nutrition) }
        case "welcome-workout": { leave(for: .workout) }
        default: nil
        }
    }

    private func leave(for tab: AppTab) {
        dismiss()
        navigator.tab = tab
    }
}
