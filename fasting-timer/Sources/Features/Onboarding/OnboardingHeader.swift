import SwiftUI

/// Back on the leading side and the progress as a waxing moon: a crescent on the first step,
/// full on the last.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let phases = [
        "moonphase.waxing.crescent",
        "moonphase.first.quarter",
        "moonphase.waxing.gibbous",
        "moonphase.full.moon",
    ]

    private var phase: String { Self.phases[min(index, Self.phases.count - 1)] }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .opacity(index == 0 ? 0 : 1)
            .disabled(index == 0)
            .animation(Motion.step, value: index)

            Spacer(minLength: 0)

            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: phase)
                    .contentTransition(.opacity)
                    .foregroundStyle(Theme.ink)
                Text("\(index + 1) of \(count)")
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .contentTransition(reduceMotion ? .opacity : .numericText(value: Double(index)))
            }
            .font(Theme.Typeface.label)
            .animation(Motion.step, value: index)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Spacer(minLength: 0)

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
    }
}
