import SwiftUI

/// The art and one check line above the headline. Both change together every few seconds through
/// `PaywallConfig.highlights`; with Reduce Motion they cross-fade instead of sliding.
struct HighlightTicker: View {
    let animates: Bool

    @State private var index = 0

    private var highlight: PaywallHighlight { PaywallConfig.highlights[index] }

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(decorative: highlight.art)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: Theme.Size.paywallHeroWidth, maxHeight: Theme.Size.paywallHero)
                .frame(height: Theme.Size.paywallHero)
                .id(highlight.art)
                .transition(animates ? .scale(scale: 0.9).combined(with: .opacity) : .opacity)
                .accessibilityHidden(true)
            Label {
                Text(highlight.text)
            } icon: {
                Image(systemName: "checkmark").fontWeight(.heavy)
            }
            .font(Theme.Typeface.title3)
            .foregroundStyle(highlight.tint)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.line)
            .id(index)
            .transition(animates ? .push(from: .bottom) : .opacity)
            .frame(minHeight: Theme.Size.hit)
            .clipped()
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.highlightHold)
                withAnimation(Motion.step) { index = (index + 1) % PaywallConfig.highlights.count }
            }
        }
    }
}
