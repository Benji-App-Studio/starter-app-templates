import SwiftUI

/// "How fast do you want to reach your goal?": a card with today → the goal date, a note on the
/// pace, the weekly change and the weeks; under it a 4 · 8 · 12 · 16 week slider.
struct PaceStep: View {
    @Environment(AppModel.self) private var model
    @Bindable var flow: OnboardingFlow
    @State private var slider = 0.0

    private let weeks = OnboardingConfig.paceWeeks

    var body: some View {
        let profile = flow.draft(model.profile)
        let change = OnboardingWeightChange(currentKg: profile.weightKg, targetKg: profile.targetKg)
        QuestionPage(bubble: OnboardingConfig.paceBubble) {
            VStack(spacing: Theme.Spacing.xl) {
                card(profile, change: change)
                VStack(spacing: Theme.Spacing.sm) {
                    // Thumb-wide marks pushed apart by spacers sit right over the slider's stops.
                    HStack(spacing: 0) {
                        ForEach(weeks.indices, id: \.self) { index in
                            if index > 0 { Spacer(minLength: 0) }
                            Text("\(weeks[index])")
                                .font(Theme.Typeface.numeralMedium)
                                .foregroundStyle(weeks[index] == flow.paceWeeks ? Theme.accent : Theme.blockQuiet)
                                .fixedSize()
                                .frame(width: Theme.Size.paceMark)
                        }
                    }
                    .padding(.leading, Theme.Size.planLabel + Theme.Spacing.sm)
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(OnboardingConfig.paceWeeksLabel)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.muted)
                            .frame(width: Theme.Size.planLabel, alignment: .leading)
                        Slider(value: $slider, in: 0...Double(weeks.count - 1), step: 1)
                            .tint(Theme.accent)
                            .accessibilityLabel(OnboardingConfig.paceWeeksLabel)
                            .accessibilityValue("\(flow.paceWeeks) weeks")
                    }
                }
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .padding(.top, Theme.Spacing.md)
        }
        .onAppear { slider = Double(weeks.firstIndex(of: flow.paceWeeks) ?? weeks.count - 1) }
        .onChange(of: slider) { _, new in flow.paceWeeks = weeks[min(max(Int(new.rounded()), 0), weeks.count - 1)] }
        .sensoryFeedback(trigger: flow.paceWeeks) { old, new in new > old ? .increase : .decrease }
        .animation(Motion.quick, value: flow.paceWeeks)
    }

    private func card(_ profile: Profile, change: OnboardingWeightChange) -> some View {
        let perWeek = abs(change.deltaKg) / Double(max(profile.paceWeeks, 1))
        let note = change.isSteady ? OnboardingConfig.paceSteady
            : NutritionMath.paceIsEasy(profile) ? OnboardingConfig.paceEasy : OnboardingConfig.paceHard
        return VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "calendar")
                .font(Theme.Typeface.numeralMedium)
                .foregroundStyle(Theme.record)
                .accessibilityHidden(true)
            HStack(spacing: Theme.Spacing.xs) {
                Text(OnboardingConfig.paceToday.uppercased())
                    .foregroundStyle(Theme.ink)
                Image(systemName: "arrow.right")
                    .font(Theme.Icon.bar)
                    .foregroundStyle(Theme.ink)
                    .accessibilityLabel("to")
                Text(NutritionMath.goalDate(profile).formatted(.dateTime.month(.abbreviated).day()).uppercased())
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.numericText())
            }
            .font(Theme.Typeface.title)
            Text(note)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
            HStack(spacing: Theme.Spacing.xs) {
                if !change.isSteady {
                    pill("\(Formats.weight(perWeek, model.units))/week", filled: true)
                }
                pill(Formats.count(profile.paceWeeks, "week"), filled: change.isSteady)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .cardBackground(radius: Theme.Radius.hero)
        .accessibilityElement(children: .combine)
    }

    private func pill(_ text: String, filled: Bool) -> some View {
        Text(text)
            .font(Theme.Typeface.label)
            .foregroundStyle(filled ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .background(filled ? Theme.accent : Theme.raised, in: .capsule)
            .contentTransition(.numericText())
    }
}
