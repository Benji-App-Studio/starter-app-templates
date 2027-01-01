import SwiftUI

/// Minus, the amount in the middle, plus.
struct AmountStepper: View {
    let text: String
    /// What VoiceOver calls the amount.
    let name: String
    let canLess: Bool
    let canMore: Bool
    let onLess: () -> Void
    let onMore: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            RoundButton(title: "Less", symbol: "minus", fill: Theme.inset, action: onLess)
                .disabled(!canLess)
                .opacity(canLess ? 1 : 0.4)
            Text(text)
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: text)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            RoundButton(title: "More", symbol: "plus", fill: Theme.inset, action: onMore)
                .disabled(!canMore)
                .opacity(canMore ? 1 : 0.4)
        }
        .buttonRepeatBehavior(.enabled)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(text)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment where canMore: onMore()
            case .decrement where canLess: onLess()
            default: break
            }
        }
        .sensoryFeedback(.selection, trigger: text)
    }
}
