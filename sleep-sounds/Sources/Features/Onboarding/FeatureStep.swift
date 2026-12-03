import SwiftUI

/// The three "what you get" pages: a live sound, fanned mixes, the timer and the week.
struct FeatureStep: View {
    let step: OnboardingStep
    let slide: FeatureSlide

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            StepHeader(step: step)
            switch slide {
            case .sounds: sounds
            case .mixes: mixes
            case .timer: timer
            }
        }
    }

    private var sounds: some View {
        Image(decorative: "sky-aurora")
            .resizable()
            .scaledToFill()
            .frame(height: 260)
            .frame(maxWidth: .infinity)
            .clipShape(.rect(cornerRadius: Theme.Radius.sheet))
            .overlay(alignment: .bottom) {
                LiveSoundTile()
                    .padding(Theme.Spacing.sm)
            }
            .accessibilityElement(children: .contain)
    }

    private var mixes: some View {
        let covers = Array(MixLibrary.all.prefix(3))
        return ZStack {
            ForEach(Array(covers.enumerated()), id: \.element.id) { index, mix in
                Image(decorative: mix.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 150, height: 200)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    // Only the front card carries its name; the fanned ones are art behind it.
                    .overlay(alignment: .bottomLeading) {
                        Text(index == 1 ? mix.title : "")
                            .font(Theme.Typeface.cardTitle)
                            .foregroundStyle(Theme.onSky)
                            .padding(Theme.Spacing.sm)
                    }
                    .rotationEffect(.degrees(Double(index - 1) * 9))
                    .offset(x: CGFloat(index - 1) * 90, y: index == 1 ? -12 : 8)
                    .zIndex(index == 1 ? 1 : 0)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 240)
        // Fixed 150 pt cards: the front title stops growing so it never breaks mid-word.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mixes: \(covers.map(\.title).joined(separator: ", "))")
    }

    private var timer: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(decorative: "dozy-asleep")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 160)
                .accessibilityHidden(true)
            Label("Fades out in 45 min", systemImage: "timer")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.skyTop)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.onSky, in: .capsule)
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                ForEach(Array([0.5, 0.7, 0.45, 0.8, 0.65, 0.9, 0.75].enumerated()), id: \.offset) { index, height in
                    VStack(spacing: Theme.Spacing.xxs) {
                        Capsule()
                            .fill(index == 6 ? Theme.moon : Theme.onSky.opacity(0.35))
                            .frame(width: 18, height: 70 * height)
                        Text(["M", "T", "W", "T", "F", "S", "S"][index])
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSkySecondary)
                    }
                }
            }
            // 18 pt bars: the letters under them stop growing so they keep their gaps.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
    }
}
