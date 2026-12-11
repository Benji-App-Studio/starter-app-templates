import SwiftUI

/// The first page: the bouquet, what is inside, the promise, and lines from the library fading
/// through where a review quote would sit.
struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lineIndex = 0

    private let lines = OnboardingConfig.welcomeLineIDs.compactMap { AffirmationLibrary.line(id: $0)?.text }

    var body: some View {
        ViewThatFits(in: .vertical) {
            content
            ScrollView { content }
                .scrollIndicators(.hidden)
        }
        .task {
            guard lines.count > 1 else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: Motion.quoteHold)
                guard !Task.isCancelled else { return }
                withAnimation(reduceMotion ? nil : Motion.screen) { lineIndex += 1 }
            }
        }
    }

    private var content: some View {
            VStack(spacing: Theme.Spacing.xl) {
                BreathingArt(name: "art-hero", height: Theme.Size.heroArt)

                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "laurel.leading")
                    VStack(spacing: 2) {
                        Text("\(AffirmationLibrary.all.count) affirmations")
                            .font(Theme.Typeface.title2)
                        Text("\(LibraryCategory.all.count) topics, all on your phone")
                            .font(Theme.Typeface.subheadline)
                            .foregroundStyle(Theme.secondary)
                    }
                    Image(systemName: "laurel.trailing")
                }
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Theme.ink)
                .accessibilityElement(children: .combine)

                Text(OnboardingConfig.welcomeTagline)
                    .font(Theme.Typeface.title3.weight(.regular))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)

                VStack(spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        ForEach(0..<5, id: \.self) { _ in
                            Image(systemName: "sparkle")
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(Theme.star)
                    .accessibilityHidden(true)

                    Text("“\(lines.isEmpty ? "" : lines[lineIndex % lines.count])”")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .top)
                        .id(lineIndex)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
    }
}
