import SwiftUI

/// Two bars: trying alone and with a plan.
struct WithWithoutVisual: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            DrawOnAppear { amount in
                HStack(alignment: .bottom, spacing: Theme.Spacing.xl) {
                    bar("On your own", height: 0.4 * amount, color: Theme.track, ink: Theme.muted)
                    bar("With a plan", height: 0.9 * amount, color: Theme.accent, ink: Theme.accent)
                }
            }
            .frame(height: Theme.Size.chart + 30)
            Text(ShowcaseConfig.withWithoutLine)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .card(padding: Theme.Spacing.lg)
    }

    private func bar(_ title: String, height: Double, color: Color, ink: Color) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            GeometryReader { proxy in
                VStack {
                    Spacer(minLength: 0)
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .fill(color)
                        .frame(height: proxy.size.height * height)
                }
            }
            Text(title).font(Theme.Typeface.caption.weight(.semibold)).foregroundStyle(ink)
        }
        .frame(width: 96)
        .accessibilityHidden(true)
    }
}
