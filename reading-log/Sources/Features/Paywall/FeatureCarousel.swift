import SwiftUI

/// The paywall's feature slides (see `FeatureSlide`), with page dots under them.
/// It moves on by itself every few seconds until the reader swipes it; Reduce Motion keeps it
/// still. It is a horizontal scroll view, so a vertical swipe that starts on it scrolls the page.
struct FeatureCarousel: View {
    @State private var index: Int? = 0
    @State private var touched = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let slides = PaywallConfig.slides

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 0) {
                    ForEach(Array(slides.enumerated()), id: \.offset) { position, slide in
                        FeatureSlide(slide: slide)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .containerRelativeFrame(.horizontal)
                            .id(position)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $index)
            .scrollIndicators(.hidden)
            .frame(height: Theme.Size.featureSlide)
            .onScrollPhaseChange { _, phase in
                if phase == .interacting { touched = true }
            }

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(slides.indices, id: \.self) { position in
                    Capsule()
                        .fill(position == (index ?? 0) ? Theme.accent : Theme.track)
                        .frame(width: position == (index ?? 0) ? Theme.Spacing.md : Theme.Spacing.xs, height: Theme.Spacing.xs)
                }
            }
            .animation(Motion.quick, value: index)
            .accessibilityHidden(true)
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled && !touched {
                try? await Task.sleep(for: .seconds(Motion.slideHold))
                if Task.isCancelled || touched { break }
                withAnimation(Motion.slide) { index = ((index ?? 0) + 1) % slides.count }
            }
        }
    }
}
