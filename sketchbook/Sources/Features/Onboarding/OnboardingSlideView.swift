import SwiftUI

/// One onboarding slide: illustration on top fading into the copy, or the three closing points.
struct OnboardingSlideView: View {
    let slide: OnboardingSlide
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image = slide.image {
                Image(decorative: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    .clipped()
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [.clear, Theme.night], startPoint: .top, endPoint: .bottom)
                            .frame(height: 140)
                    }
                    .accessibilityHidden(true)
            } else {
                closing
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            copy
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
                .layoutPriority(1)
        }
    }

    private var copy: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(slide.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(slide.lead)
                .font(Theme.Typeface.lead)
                .foregroundStyle(.white.opacity(0.86))
                .fixedSize(horizontal: false, vertical: true)
            Text(slide.body)
                .font(Theme.Typeface.callout)
                .foregroundStyle(.white.opacity(0.7))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// At accessibility sizes the decorative covers step aside so the points can wrap in full.
    private var closing: some View {
        ScrollView {
            closingStack
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var closingStack: some View {
        VStack(spacing: Theme.Spacing.xl) {
            if !dynamicTypeSize.isAccessibilitySize {
                ZStack {
                    ForEach(Array(["cover-waves", "cover-lemons", "cover-cat"].enumerated()), id: \.offset) { offset, cover in
                        JournalCover(coverID: cover, band: CoverConfig.bands[offset + 1], width: 110)
                            .rotationEffect(.degrees(Double(offset - 1) * 9))
                            .offset(x: CGFloat(offset - 1) * 70, y: CGFloat(abs(offset - 1)) * 10)
                    }
                }
                .padding(.top, Theme.Spacing.section * 2)
            }
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(slide.points) { point in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: point.symbol)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 28)
                            .accessibilityHidden(true)
                        Text(point.text)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(minHeight: 54)
                    .background(.white.opacity(0.08), in: .rect(cornerRadius: Theme.Radius.control))
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, dynamicTypeSize.isAccessibilitySize ? Theme.Spacing.section * 2 : 0)
        }
    }
}
