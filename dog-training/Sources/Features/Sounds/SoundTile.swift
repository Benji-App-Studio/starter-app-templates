import SwiftUI

/// One sound in the two-column grid: a colour tile with the title on top, Biscuit in the corner and
/// a white play/pause disc. The playing tile's symbol pulses (off under Reduce Motion). Text, art and
/// the button each have their own corner, so nothing overlaps.
struct SoundTile: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sound: SoothingSound
    let isPlaying: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Text(sound.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.leading)
                    .padding(.trailing, Theme.Spacing.sm)
                Spacer(minLength: Theme.Spacing.xs)
                HStack(alignment: .bottom, spacing: 0) {
                    Image(systemName: isLocked ? "crown.fill" : (isPlaying ? "pause.fill" : "play.fill"))
                        .font(.body.weight(.bold))
                        .foregroundStyle(isLocked ? Theme.onSun : Theme.onPaper)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: Theme.Size.playDisc, height: Theme.Size.playDisc)
                        .background(isLocked ? Theme.sun : Theme.paper, in: .circle)
                    Spacer(minLength: 0)
                    Mascot(pose: sound.pose, size: Theme.Size.soundArt)
                        .offset(x: Theme.Spacing.xs, y: Theme.Spacing.xs)
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.soundTile, alignment: .topLeading)
            .background(TilePalette.color(at: (SoothingSound.allCases.firstIndex(of: sound) ?? 0) + 3), in: .rect(cornerRadius: Theme.Radius.row))
            .overlay(alignment: .topTrailing) {
                if isPlaying {
                    Image(systemName: "waveform")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .symbolEffect(.variableColor.iterative, isActive: !reduceMotion)
                        .padding(Theme.Spacing.sm)
                        .accessibilityHidden(true)
                }
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        // Fixed-width tiles: text stops growing at the largest non-accessibility size so titles fit.
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(sound.title), \(sound.subtitle)")
        .accessibilityValue(isPlaying ? "Playing" : (isLocked ? "Included with a subscription" : ""))
        .accessibilityHint(isPlaying ? "Pauses" : "Plays")
        .accessibilityAddTraits(.isButton)
    }
}
