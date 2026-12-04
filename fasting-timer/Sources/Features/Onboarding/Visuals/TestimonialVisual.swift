import SwiftUI

/// A sample review card. The words live in `ShowcaseConfig`; replace them with real ones.
struct TestimonialVisual: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .flag, size: Theme.Size.stepArt)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.xxs) {
                    ForEach(0..<5, id: \.self) { _ in
                        Image(systemName: "star.fill").foregroundStyle(Theme.star)
                    }
                }
                .accessibilityLabel("Five stars")
                Text("“\(ShowcaseConfig.testimonialQuote)”")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Text(ShowcaseConfig.testimonialName).font(Theme.Typeface.headline)
                    Spacer()
                    Text(ShowcaseConfig.testimonialResult)
                        .font(Theme.Typeface.badge)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.successSoft, in: .capsule)
                }
                .foregroundStyle(Theme.ink)
            }
            .card(padding: Theme.Spacing.lg)
        }
    }
}
