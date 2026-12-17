import SwiftUI

/// The picture above each feature slide. Slide one is the generated hero, full bleed; the others are drawn
/// from the app's own parts (the dial, the headstocks, a course card, chord boxes).
struct SlideArt: View {
    let art: OnboardingSlide.Art

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathing = false
    @State private var drifting = false

    var body: some View {
        Group {
            if art == .tune {
                hero
            } else {
                content
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.Size.slideArt)
                    .scaleEffect(breathing ? Motion.breathScale : 1)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.breath.repeatForever(autoreverses: true)) { breathing = true }
            withAnimation(Motion.kenBurns.repeatForever(autoreverses: true)) { drifting = true }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch art {
        case .tune: hero
        case .tunings: tunings
        case .lessons: lessons
        case .chords: chords
        }
    }

    /// Full bleed: the photo drifts in very slowly inside an arc-bottomed frame and fades into the
    /// page, with the in-tune pill resting on the curve.
    private var hero: some View {
        Color.clear
            .overlay {
                Image("Hero")
                    .resizable()
                    .scaledToFill()
                    .scaleEffect(drifting ? Motion.kenBurnsScale : 1)
            }
            .overlay {
                LinearGradient(colors: [.clear, .clear, Theme.background.opacity(0.55)],
                               startPoint: .top, endPoint: .bottom)
            }
            .clipShape(ArcBottom())
            .overlay(alignment: .bottom) {
                Label("E · In tune", systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onSuccess)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.success, in: .capsule)
                    .neonGlow(Theme.success)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .padding(.bottom, Theme.Spacing.section * 1.6)
            }
    }

    private var tunings: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("ALL TUNED")
                    .font(Theme.Typeface.overline)
                    .foregroundStyle(Theme.success)
                TunerDial(cents: 0, hasSignal: true, isInTune: true, noteName: "D", octave: 3, compact: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .dynamicTypeSize(...DynamicTypeSize.large)
            HStack(spacing: Theme.Spacing.sm) {
                instrumentBubble(InstrumentLibrary.bass, color: Theme.magenta, label: "Bass")
                instrumentBubble(InstrumentLibrary.guitar, color: Theme.success, label: "Guitar")
                instrumentBubble(InstrumentLibrary.violin, color: Theme.gold, label: "Violin")
                instrumentBubble(InstrumentLibrary.ukulele, color: Theme.violet, label: "Ukulele")
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        // The dial card takes whatever height the bubbles leave, so the art never grows past its
        // slot and over the slide's title.
        .frame(height: Theme.Size.slideArt)
    }

    private func instrumentBubble(_ instrument: Instrument, color: Color, label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(instrument.headstock)
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.xs)
                .frame(width: Theme.Size.thumb + Theme.Spacing.md, height: Theme.Size.thumb + Theme.Spacing.md)
                .background(color.opacity(0.85), in: .circle)
                .clipShape(.circle)
            Text(label)
                .font(Theme.Typeface.small.weight(.semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private var lessons: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image("Course1")
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.courseArt)
                .frame(maxWidth: .infinity)
                .clipped()
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Overline(text: "COURSE 1 · LESSON 1", color: Theme.accent)
                Text("Learn to play open strings")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                HStack(spacing: Theme.Spacing.xs) {
                    ProgressView(value: 0.6)
                        .tint(Theme.accent)
                    Text("PERFECT")
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(Theme.onGold)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, 2)
                        .background(Theme.gold, in: .capsule)
                }
            }
            .padding(Theme.Spacing.md)
        }
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(Theme.hairline, lineWidth: Theme.Stroke.hairline))
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var chords: some View {
        HStack(alignment: .center, spacing: -Theme.Spacing.md) {
            chordCard("C", highlighted: false)
                .rotationEffect(.degrees(-7))
            chordCard("E", highlighted: true)
                .zIndex(1)
            chordCard("Am", highlighted: false)
                .rotationEffect(.degrees(7))
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func chordCard(_ name: String, highlighted: Bool) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            ChordDiagram(shape: ChordLibrary.chord(named: name))
                .frame(width: highlighted ? Theme.Size.smallDiagram : Theme.Size.smallDiagram * 0.8)
            Text(name)
                .font(Theme.Typeface.title2)
                .foregroundStyle(highlighted ? Theme.gold : Theme.ink)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.row)
                .stroke(highlighted ? Theme.gold : Theme.hairline, lineWidth: highlighted ? Theme.Stroke.selected : Theme.Stroke.hairline)
        }
        .neonGlow(Theme.gold, isOn: highlighted)
    }
}
