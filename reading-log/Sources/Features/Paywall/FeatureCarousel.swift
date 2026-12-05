import SwiftUI

/// The paywall's feature slides: a symbol in a speech bubble next to Quill, a title and a line.
/// It moves on by itself every few seconds until the reader swipes; Reduce Motion keeps it still.
struct FeatureCarousel: View {
    @State private var index = 0
    @State private var touched = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let slides = PaywallConfig.slides

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            TabView(selection: $index) {
                ForEach(Array(slides.enumerated()), id: \.offset) { position, slide in
                    VStack(spacing: Theme.Spacing.sm) {
                        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                            Mascot(pose: .avatar, size: Theme.Size.avatar)
                            Image(systemName: slide.symbol)
                                .font(.system(size: 34))
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.badge + Theme.Spacing.xl, height: Theme.Size.badge)
                                .background(Theme.surface, in: UnevenRoundedRectangle(
                                    topLeadingRadius: Theme.Radius.card, bottomLeadingRadius: Theme.Radius.small,
                                    bottomTrailingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card
                                ))
                        }
                        Text(slide.title.uppercased())
                            .font(Theme.Typeface.headline)
                            .kerning(0.8)
                            .foregroundStyle(Theme.ink)
                        Text(slide.text)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .tag(position)
                    .accessibilityElement(children: .combine)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: Theme.Size.ring)
            .simultaneousGesture(DragGesture(minimumDistance: 8).onChanged { _ in touched = true })

            HStack(spacing: Theme.Spacing.xs) {
                ForEach(slides.indices, id: \.self) { position in
                    Capsule()
                        .fill(position == index ? Theme.accent : Theme.track)
                        .frame(width: position == index ? Theme.Spacing.md : Theme.Spacing.xs, height: Theme.Spacing.xs)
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
                withAnimation(Motion.slide) { index = (index + 1) % slides.count }
            }
        }
    }
}
