import SwiftUI

/// Which tiles the day page has, and how many glasses are the goal.
struct CustomizeSheet: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        SheetPage(title: "Your day page") {
            VStack(spacing: 0) {
                row("Water", isOn: $model.showsWater)
                if model.showsWater {
                    AmountStepper(text: model.waterGoal.counted("glass", "glasses"), name: "Water goal", canLess: model.waterGoal > 1, canMore: model.waterGoal < 20,
                                  onLess: { model.waterGoal -= 1 }, onMore: { model.waterGoal += 1 })
                        .padding(Theme.Spacing.xs)
                    Text("One glass is 250 ml, about 8 oz.")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.muted)
                        .padding(.bottom, Theme.Spacing.sm)
                }
                RowLine()
                row("Moving and sport", isOn: $model.showsActivity)
                if model.answers.care.allowsFasting {
                    RowLine()
                    row("Fasting hours", isOn: $model.fastingEnabled)
                }
            }
            .card(padding: 0)
            .animation(Motion.step, value: model.showsWater)
            if !model.answers.care.allowsFasting {
                Text("Fasting is not part of your plan. Please ask your doctor first.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .presentationDetents([.medium, .large])
        .onChange(of: model.fastingEnabled) { _, isOn in if !isOn { model.fastStart = nil } }
    }

    private func row(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(Theme.Typeface.strong)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 58)
    }
}
