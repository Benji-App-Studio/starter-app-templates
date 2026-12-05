import SwiftUI

/// Glasses of water against the daily goal, with minus and plus.
struct WaterCounter: View {
    @Binding var glasses: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            step("minus", label: "One glass less", enabled: glasses > 0) { glasses -= 1 }
            VStack(spacing: Theme.Spacing.xxs) {
                Text("\(glasses) / \(CycleConfig.waterGoalGlasses)")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(glasses)))
                Text("\(glasses * CycleConfig.glassMilliliters) ml")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                ProgressBar(value: min(Double(glasses) / Double(CycleConfig.waterGoalGlasses), 1))
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            step("plus", label: "One glass more", enabled: true) { glasses += 1 }
        }
        .animation(Motion.value, value: glasses)
        .sensoryFeedback(.increase, trigger: glasses)
    }

    private func step(_ symbol: String, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.accentSoft, in: .circle)
        }
        .buttonStyle(PressStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : Theme.disabledOpacity)
        .accessibilityLabel(label)
    }
}
