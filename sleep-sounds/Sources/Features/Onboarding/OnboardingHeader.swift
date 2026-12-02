import SwiftUI

/// Back on the left, and the progress on the right as the moon filling in, new to full.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    private static let phases = [
        "moonphase.new.moon",
        "moonphase.waxing.crescent",
        "moonphase.first.quarter",
        "moonphase.waxing.gibbous",
        "moonphase.full.moon",
    ]

    /// Spreads any number of steps over the five phases, so editing the steps keeps it full at the end.
    private var phase: String {
        guard count > 1 else { return Self.phases[Self.phases.count - 1] }
        let position = Double(index) / Double(count - 1) * Double(Self.phases.count - 1)
        return Self.phases[Int(position.rounded())]
    }

    var body: some View {
        HStack {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .buttonStyle(DiscButtonStyle(diameter: Theme.Size.tapTarget, fill: .clear))
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
                .animation(Motion.step, value: index == 0)

            Spacer()

            Image(systemName: phase)
                .font(.title2)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
                .animation(Motion.step, value: phase)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .accessibilityElement()
                .accessibilityLabel("Step \(index + 1) of \(count)")
        }
    }
}
