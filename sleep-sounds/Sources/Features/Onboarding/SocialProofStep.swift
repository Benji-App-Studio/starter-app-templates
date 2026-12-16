import SwiftUI

/// "Made for slow, quiet nights": the kicker and title, three laurel facts, then five gold stars
/// over one quote at a time that turns every few seconds.
struct SocialProofStep: View {
    let step: OnboardingStep
    @State private var quote = 0

    private let quotes = OnboardingConfig.quotes

    var body: some View {
        VStack(spacing: Theme.Spacing.hero) {
            StepHeader(step: step)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.md) { badges }
                VStack(spacing: Theme.Spacing.md) { badges }
            }
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(0..<5, id: \.self) { _ in
                        Image(systemName: "star.fill")
                    }
                }
                .font(.title2)
                .foregroundStyle(Theme.moon)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Five stars")
                VStack(spacing: Theme.Spacing.xs) {
                    Text("“\(quotes[quote].text)”")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onSky)
                    Text("— \(quotes[quote].author)")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onSkySecondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .id(quote)
                .transition(.opacity)
                .accessibilityElement(children: .combine)
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(quotes.indices, id: \.self) { index in
                        Circle()
                            .fill(Theme.onSky.opacity(index == quote ? 0.9 : 0.25))
                            .frame(width: 6, height: 6)
                    }
                }
                .accessibilityHidden(true)
            }
            .animation(Motion.step, value: quote)
        }
        .padding(.top, Theme.Spacing.xl)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(4))
                quote = (quote + 1) % quotes.count
            }
        }
    }

    @ViewBuilder private var badges: some View {
        LaurelBadge(value: "\(SoundLibrary.all.count)", label: "sounds")
        LaurelBadge(value: "No ads", label: "ever")
        LaurelBadge(value: "Offline", label: "all night")
    }
}
