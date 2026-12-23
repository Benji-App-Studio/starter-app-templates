import SwiftUI

/// One lesson card: words, or a note on the tab staff, or a chord box with finger help. Notes and
/// chords have "Hear it" and show when the tuner heard them.
struct LessonStepCard: View {
    let step: LessonStep
    let isHeard: Bool
    let isListening: Bool
    let leftHanded: Bool
    let onHear: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsFingerHelp = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            switch step.kind {
            case .read:
                Image(systemName: "lightbulb.max.fill")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.gold)
                    .accessibilityHidden(true)
                texts
            case let .note(string, fret):
                Overline(text: "Play this note", color: Theme.accent)
                texts
                TabStaff(string: string, fret: fret, isHeard: isHeard)
                    .padding(.vertical, Theme.Spacing.xs)
                listenRow
            case let .chord(name):
                Overline(text: "Play the \(name) chord", color: Theme.accent)
                texts
                HStack {
                    Spacer()
                    ChordDiagram(shape: ChordLibrary.chord(named: name), leftHanded: leftHanded)
                        .frame(width: Theme.Size.chordDiagram * 0.8)
                        .overlay(alignment: .topTrailing) {
                            if isHeard {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(Theme.Typeface.title)
                                    .foregroundStyle(Theme.success)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                    Spacer()
                }
                fingerHelp
                listenRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.lg)
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(isHeard ? Theme.success : .clear, lineWidth: Theme.Stroke.selected)
        }
        .animation(Motion.animation(Motion.feedback, reduceMotion: reduceMotion), value: isHeard)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(step.title)
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(step.body)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var listenRow: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onHear) {
                Label("Hear it", systemImage: "speaker.wave.2.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.accentSoft, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier("lesson-hear")
            Spacer(minLength: Theme.Spacing.xs)
            Label(statusText, systemImage: isHeard ? "checkmark.circle.fill" : "waveform")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(isHeard ? Theme.success : Theme.muted)
                .symbolEffect(.variableColor.iterative, isActive: isListening && !isHeard && !reduceMotion)
                .contentTransition(.opacity)
        }
    }

    private var statusText: String {
        if isHeard { return "Heard it!" }
        return isListening ? "Listening…" : "Mic off"
    }

    private var fingerHelp: some View {
        DisclosureGroup(isExpanded: $showsFingerHelp) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(1...4, id: \.self) { finger in
                    HStack(spacing: Theme.Spacing.sm) {
                        Text("\(finger)")
                            .font(Theme.Typeface.caption.weight(.heavy))
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.check, height: Theme.Size.check)
                            .background(ChordDiagram.color(finger: finger), in: .circle)
                        Text(["Index finger", "Middle finger", "Ring finger", "Little finger"][finger - 1])
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
                Text("X: don't play that string. O: play it open. Press just behind the fret with your fingertips.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, Theme.Spacing.xs)
        } label: {
            Label("How to place your fingers?", systemImage: "hand.point.up.left.fill")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.tapTarget)
        }
        .tint(Theme.muted)
        .accessibilityIdentifier("lesson-finger-help")
    }
}
