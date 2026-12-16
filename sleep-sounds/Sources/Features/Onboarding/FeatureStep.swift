import SwiftUI

/// The three "what you get" pages: a campfire with a live sound under it, a tilted wall of mixes,
/// and a quiet night log with Dozy asleep over it.
struct FeatureStep: View {
    let step: OnboardingStep
    let slide: FeatureSlide

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            StepHeader(step: step)
            switch slide {
            case .sounds: sounds
            case .mixes: mixes
            case .timer: timer
            }
        }
        .padding(.top, Theme.Spacing.lg)
    }

    private var sounds: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(decorative: "art-campfire")
                .resizable()
                .scaledToFill()
                .frame(height: 300)
                .frame(maxWidth: .infinity)
                .clipped()
                .mask(fadeMask)
                .padding(.horizontal, -Theme.Spacing.gutter)
                .accessibilityHidden(true)
            LiveSoundTile()
                .padding(.horizontal, Theme.Spacing.md)
        }
    }

    private var mixes: some View {
        let covers = MixLibrary.all.map(\.cover) + ["art-reading", "sky-aurora", "sky-lake", "art-window", "art-meadow", "sky-hills", "art-campfire"]
        let columns = Array(repeating: GridItem(.fixed(130), spacing: Theme.Spacing.sm), count: 3)
        // Drawn as an overlay on a fixed-height box, so the wide tilted wall never widens the page.
        return Color.clear
            .frame(height: 340)
            .frame(maxWidth: .infinity)
            .overlay {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(Array(covers.prefix(12).enumerated()), id: \.offset) { _, cover in
                        Image(decorative: cover)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 130, height: 130)
                            .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    }
                }
                .fixedSize()
                .rotationEffect(.degrees(-14))
            }
            .clipped()
            .mask(fadeMask)
            .padding(.horizontal, -Theme.Spacing.gutter)
            // Breathing room under the title, so the top row of covers never touches it.
            .padding(.top, Theme.Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mixes: \(MixLibrary.all.map(\.title).joined(separator: ", "))")
    }

    private var timer: some View {
        VStack(spacing: -Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(Array(OnboardingConfig.nightLog.enumerated()), id: \.offset) { index, entry in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: entry.symbol)
                            .foregroundStyle(Theme.moon)
                            .frame(width: Theme.Size.symbolColumn)
                            .accessibilityHidden(true)
                        Text(entry.label)
                            .foregroundStyle(Theme.onSky)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(entry.time)
                            .foregroundStyle(Theme.onSkySecondary)
                            .monospacedDigit()
                    }
                    .font(Theme.Typeface.callout)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.answer)
                    .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.answer))
                    // Older lines fade back, like the night going quiet.
                    .opacity(0.35 + 0.65 * Double(index + 1) / Double(OnboardingConfig.nightLog.count))
                    .accessibilityElement(children: .combine)
                }
            }
            Image(decorative: "dozy-asleep")
                .resizable()
                .scaledToFit()
                .frame(width: 210)
                .accessibilityHidden(true)
        }
    }

    /// Fades art into the sky at its top and bottom edges.
    private var fadeMask: some View {
        LinearGradient(stops: [
            .init(color: .clear, location: 0),
            .init(color: .black, location: 0.18),
            .init(color: .black, location: 0.8),
            .init(color: .clear, location: 1),
        ], startPoint: .top, endPoint: .bottom)
    }
}
