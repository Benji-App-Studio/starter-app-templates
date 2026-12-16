import SwiftUI

/// The first page: the bouquet, what is inside, the promise, and lines from the library fading
/// through where a review quote would sit.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var lineIndex = 0

    private let lines = OnboardingConfig.welcomeLineIDs.compactMap { AffirmationLibrary.line(id: $0)?.text }

    var body: some View {
        ViewThatFits(in: .vertical) {
            // The page's three parts spread like the reference: the bouquet high, the promise in
            // the middle, the rotating line resting just above the button.
            VStack(spacing: 0) {
                art
                    .padding(.top, Theme.Spacing.xl)
                Spacer(minLength: Theme.Spacing.xl)
                promise
                Spacer(minLength: Theme.Spacing.xl)
                rotatingLine
                    .padding(.bottom, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)

            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    art
                    promise
                    rotatingLine
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity)
        .task {
            guard lines.count > 1 else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.quoteHold)
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : Motion.screen) { lineIndex += 1 }
            }
        }
    }

    private var art: some View {
        BreathingArt(name: "art-hero", height: Theme.Size.heroArt)
    }

    private var promise: some View {
        VStack(spacing: Theme.Spacing.xl) {
            HStack(spacing: Theme.Spacing.sm) {
                // At the largest sizes the laurels would squeeze the count into broken words.
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "laurel.leading")
                }
                VStack(spacing: 2) {
                    Text("\(AffirmationLibrary.all.count) affirmations")
                        .font(Theme.Typeface.title2.weight(.medium))
                    Text("\(LibraryCategory.all.count) topics, all on your phone")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "laurel.trailing")
                }
            }
            .font(.system(size: 44, weight: .light))
            .foregroundStyle(Theme.ink)
            .accessibilityElement(children: .combine)

            Text(OnboardingConfig.welcomeTagline)
                .font(Theme.Typeface.title3.weight(.regular))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var rotatingLine: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "sparkle")
                }
            }
            .font(.footnote)
            .foregroundStyle(Theme.star)
            .accessibilityHidden(true)

            Text("\u{201C}\(lines.isEmpty ? "" : lines[lineIndex % lines.count])\u{201D}")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .top)
                .id(lineIndex)
                .transition(.opacity)
        }
    }
}
