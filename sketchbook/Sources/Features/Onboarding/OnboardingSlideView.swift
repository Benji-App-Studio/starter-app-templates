import SwiftUI

/// One onboarding slide: illustration on top fading into the copy, or the three closing points.
struct OnboardingSlideView: View {
    let slide: OnboardingSlide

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
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(slide.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(slide.lead)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
            Text(slide.body)
                .font(Theme.Typeface.body)
                .foregroundStyle(.white.opacity(0.78))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var closing: some View {
        VStack(spacing: Theme.Spacing.xl) {
            ZStack {
                ForEach(Array(["cover-waves", "cover-lemons", "cover-cat"].enumerated()), id: \.offset) { offset, cover in
                    JournalCover(coverID: cover, band: CoverConfig.bands[offset + 1], width: 110)
                        .rotationEffect(.degrees(Double(offset - 1) * 9))
                        .offset(x: CGFloat(offset - 1) * 70, y: CGFloat(abs(offset - 1)) * 10)
                }
            }
            .padding(.top, Theme.Spacing.section * 2)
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
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 54)
                    .background(.white.opacity(0.08), in: .rect(cornerRadius: Theme.Radius.control))
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
        }
    }
}
