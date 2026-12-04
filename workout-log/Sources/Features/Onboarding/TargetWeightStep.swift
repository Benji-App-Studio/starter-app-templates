import SwiftUI

/// "What's your target weight?": the target in big numbers, a card saying how big the change is,
/// and the ruler with the stretch between now and the target lit.
struct TargetWeightStep: View {
    @Environment(AppModel.self) private var model
    @Bindable var flow: OnboardingFlow
    @State private var index = 0

    var body: some View {
        let scale = WeightScale(units: model.units)
        let current = scale.tick(for: flow.weightKg)
        QuestionPage(bubble: OnboardingConfig.targetBubble, title: OnboardingConfig.targetTitle) {
            VStack(spacing: Theme.Spacing.lg) {
                HeroValue(value: scale.text(flow.targetKg), unit: scale.unitLabel)
                TargetCard(currentKg: flow.weightKg, targetKg: flow.targetKg, units: model.units)
                RulerPicker(axis: .horizontal, count: scale.count, majorEvery: scale.majorEvery, index: $index,
                            highlight: min(current, index)...max(current, index))
                    .padding(.horizontal, -Theme.Spacing.gutter)
                    .accessibilityLabel(OnboardingConfig.targetTitle)
                    .accessibilityValue("\(scale.text(flow.targetKg)) \(scale.unitLabel)")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Theme.Spacing.md)
        }
        .onAppear { index = scale.tick(for: flow.targetKg) }
        .onChange(of: index) { _, new in flow.targetKg = WeightScale(units: model.units).kilograms(for: new) }
    }
}
