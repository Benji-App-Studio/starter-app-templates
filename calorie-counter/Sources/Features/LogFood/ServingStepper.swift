import SwiftUI

/// Servings in half steps from 0.5 to 10, between two square buttons.
struct ServingStepper: View {
    @Binding var servings: Double

    static let step = 0.5
    static let range = 0.5...10.0

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text("Servings")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            StepButton(title: "Fewer servings", systemImage: "minus", isEnabled: servings > Self.range.lowerBound, action: decrement)
            Text(servings, format: .number.precision(.fractionLength(0...1)))
                .font(Theme.Typeface.figure)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: servings))
                .frame(minWidth: Theme.Size.stepperValue)
            StepButton(title: "More servings", systemImage: "plus", isEnabled: servings < Self.range.upperBound, action: increment)
        }
        .animation(Motion.quick, value: servings)
        .sensoryFeedback(.selection, trigger: servings)
        // One adjustable element for VoiceOver: swipe up or down to change the servings.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Servings")
        .accessibilityValue(servings.formatted(.number.precision(.fractionLength(0...1))))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: increment()
            case .decrement: decrement()
            @unknown default: break
            }
        }
    }

    private func increment() {
        servings = min(Self.range.upperBound, servings + Self.step)
    }

    private func decrement() {
        servings = max(Self.range.lowerBound, servings - Self.step)
    }
}
