import SwiftUI

/// Step 11: when would you like to breathe? Then press and hold for a "high five" to commit.
struct DayTimeStep: View {
    @Binding var dayTime: DayTime?
    @Binding var committed: Bool
    let onCommit: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(emphasis: "When would you like to breathe?", detail: "All you need is a few minutes a day.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(DayTime.allCases) { option in
                    DuskOptionRow(title: option.title, symbol: option.symbol, isSelected: dayTime == option) {
                        dayTime = option
                    }
                }
            }
            if dayTime != nil {
                VStack(spacing: Theme.Spacing.sm) {
                    HoldButton(symbol: committed ? "checkmark" : "hand.raised.fill",
                               caption: committed ? "Committed" : "High five", fillSeconds: 0.8) {
                    } onRelease: {
                    } onFilled: {
                        guard !committed else { return }
                        committed = true
                        onCommit()
                    }
                    Text(committed ? "Nice. See you then." : "Press and hold to commit")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.Dusk.secondary)
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: dayTime)
        .sensoryFeedback(.selection, trigger: dayTime)
        .sensoryFeedback(.success, trigger: committed) { _, new in new }
    }
}
