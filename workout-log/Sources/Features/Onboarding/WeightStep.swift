import SwiftUI

/// "What do you weigh right now?": kg · lbs toggle (the app-wide unit), the weight in big
/// numbers, a live BMI card and a horizontal ruler.
struct WeightStep: View {
    @Environment(AppModel.self) private var model
    @Bindable var flow: OnboardingFlow
    @State private var index = 0

    var body: some View {
        @Bindable var model = model
        let scale = WeightScale(units: model.units)
        QuestionPage(bubble: OnboardingConfig.weightBubble) {
            RackStack(alignment: .center, spacing: Theme.Spacing.lg) {
                PillSegment(items: [(WeightUnit.kg, OnboardingConfig.kgLabel), (WeightUnit.lb, OnboardingConfig.lbsLabel)], selection: $model.units)
                    .frame(maxWidth: Theme.Size.unitToggle)
                HeroValue(value: scale.text(flow.weightKg), unit: scale.unitLabel)
                BMICard(weightKg: flow.weightKg, heightCm: flow.heightCm)
                RulerPicker(axis: .horizontal, count: scale.count, majorEvery: scale.majorEvery, index: $index)
                    .id(model.units)
                    .padding(.horizontal, -Theme.Spacing.gutter)
                    .accessibilityLabel(OnboardingConfig.weightBubble)
                    .accessibilityValue("\(scale.text(flow.weightKg)) \(scale.unitLabel)")
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear { index = scale.tick(for: flow.weightKg) }
        .onChange(of: model.units) { index = WeightScale(units: model.units).tick(for: flow.weightKg) }
        .onChange(of: index) { _, new in flow.weightKg = WeightScale(units: model.units).kilograms(for: new) }
    }
}
