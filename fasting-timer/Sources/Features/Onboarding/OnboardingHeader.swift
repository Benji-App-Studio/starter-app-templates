import SwiftUI

/// A round back button and a short segmented progress bar, one segment per chapter of the quiz
/// (about you, meals, habits, motivation, your plan). The current segment fills as you go.
struct OnboardingHeader: View {
    /// How full each segment is, 0...1, in order.
    let segments: [Double]
    var track: Color = Theme.track
    let onBack: () -> Void

    private var overall: Double {
        segments.isEmpty ? 0 : segments.reduce(0, +) / Double(segments.count)
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: Theme.Size.backGlyph, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.backButton, height: Theme.Size.backButton)
                    .background(Theme.surface, in: .circle)
                    .overlay { Circle().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline) }
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(segments.indices, id: \.self) { index in
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(track)
                            Capsule().fill(Theme.accent)
                                .frame(width: proxy.size.width * segments[index])
                        }
                    }
                    .frame(height: Theme.Size.progressBar)
                }
            }
            .frame(maxWidth: Theme.Size.progressWidth)
            .frame(maxWidth: .infinity)
            .animation(Motion.value, value: segments)
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue("\(Int(overall * 100)) percent")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }
}
