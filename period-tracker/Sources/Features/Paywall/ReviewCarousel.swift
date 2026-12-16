import SwiftUI

/// Five stars over a review that changes every few seconds, as the reference rotates them.
struct ReviewCarousel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private var review: (name: String, text: String) {
        PaywallConfig.reviews[index % PaywallConfig.reviews.count]
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { _ in Image(systemName: "star.fill") }
            }
            .font(.title3)
            .foregroundStyle(Theme.star)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Five stars")
            VStack(spacing: Theme.Spacing.xxs) {
                Text(review.text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("- \(review.name)")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
            }
            .id(index)
            .transition(.opacity)
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.screen, value: index)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(4))
                index += 1
            }
        }
    }
}
