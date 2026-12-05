import SwiftUI

/// Back chevron and a thin progress bar across the top of each question.
struct OnboardingHeader: View {
    let progress: Double
    let back: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: back)
                .labelStyle(.iconOnly)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.raised)
                    Capsule().fill(Theme.accent).frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 6)
            .animation(Motion.fill, value: progress)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
            Color.clear.frame(width: Theme.Size.minTap, height: 1)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xs)
    }
}
