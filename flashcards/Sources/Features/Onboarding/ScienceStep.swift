import SwiftUI

struct ScienceStep: View {
    @ScaledMetric(relativeTo: .caption) private var swatchLift: CGFloat = 4
    let next: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.md) {
                Spacer(minLength: 0)
                Text("Spaced repetition goes back to research from")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("1885")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.accent)
                Text("\(Text("when Hermann Ebbinghaus measured ").foregroundStyle(Theme.ink))\(Text("how fast we forget").foregroundStyle(Theme.accent)), and how review stops it.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                ForgettingCurve()
                    .frame(height: 120)
                    .padding(.top, Theme.Spacing.xs)
                // Side by side when both fit on one line, stacked at large text sizes.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Theme.Spacing.md) { legendItems }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) { legendItems }
                }
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                Rectangle().fill(Theme.hairline).frame(height: 1).padding(.horizontal, Theme.Spacing.xl)
                Text("\"Memory: A Contribution to Experimental Psychology\" (1885)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                Spacer(minLength: 0)
            }
            PrimaryButton(title: "Continue", action: next)
                .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.md)
    }

    @ViewBuilder private var legendItems: some View {
        legend(Theme.muted, "Without review")
        legend(Theme.accent, "With spaced reviews")
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        let lift = swatchLift
        return HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Capsule().fill(color).frame(width: 14, height: 4)
                // Sits at the middle of the first line, also when the label wraps.
                .alignmentGuide(.firstTextBaseline) { $0.height / 2 + lift }
            Text(text)
        }
    }
}
