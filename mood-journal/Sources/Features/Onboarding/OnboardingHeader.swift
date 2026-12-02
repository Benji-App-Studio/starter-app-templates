import SwiftUI

/// Back and a thin progress line. It never moves; the line fills in the colour of the mood the
/// person tried on the first page.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let tint: Color
    let onBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
                .accessibilityHidden(index == 0)
                .buttonStyle(PressStyle())

            BarShape(fraction: Double(index + 1) / Double(count))
                .fill(tint)
                .background(Theme.hairline, in: .capsule)
                .frame(height: Theme.Size.progressHeight)
                .animation(reduceMotion ? nil : Motion.step, value: index)
                .animation(Motion.wash, value: tint)
                .accessibilityElement()
                .accessibilityLabel("Page \(index + 1) of \(count)")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
        .padding(.horizontal, Theme.Spacing.gutter - Theme.Spacing.sm)
        .padding(.top, Theme.Spacing.xs)
    }
}
