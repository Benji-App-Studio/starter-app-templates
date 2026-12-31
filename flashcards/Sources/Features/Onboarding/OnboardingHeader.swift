import SwiftUI

/// Back and the pages done so far, the same on every page that has them.
struct OnboardingHeader: View {
    let progress: Double
    let onBack: () -> Void
    /// Leaves out a page that only asks for a permission.
    let onSkip: (() -> Void)?

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: onBack) {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            GeometryReader { proxy in
                Capsule()
                    .fill(.white.opacity(0.25))
                    .overlay(alignment: .leading) {
                        Capsule().fill(.white).frame(width: max(12, proxy.size.width * progress))
                    }
            }
            .frame(height: 6)
            .animation(Motion.fill, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
            ZStack {
                if let onSkip {
                    Button(action: onSkip) {
                        Text("Skip")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                    .transition(.opacity.animation(Motion.fade))
                }
            }
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
        .padding(.horizontal, Theme.Spacing.xxs)
    }
}
