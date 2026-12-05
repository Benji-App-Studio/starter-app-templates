import SwiftUI

/// One sound: its symbol, title and line, and a play or pause button.
struct SoundRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let sound: SoothingSound
    let isCurrent: Bool
    let isPlaying: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: sound.symbol)
                    .font(.title3)
                    .foregroundStyle(Theme.skyInk)
                    .symbolEffect(.variableColor.iterative, isActive: isPlaying && !reduceMotion)
                    .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                    .background(Theme.sky, in: .rect(cornerRadius: Theme.Radius.row))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(sound.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(sound.subtitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isLocked ? "crown.fill" : (isPlaying ? "pause.circle.fill" : "play.circle.fill"))
                    .font(.title)
                    .foregroundStyle(isLocked ? Theme.caramel : Theme.accent)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(Theme.Spacing.sm)
            .background(isCurrent ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isCurrent)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(isPlaying ? "Playing" : (isLocked ? "Included with a subscription" : ""))
        .accessibilityHint(isPlaying ? "Pauses" : "Plays")
    }
}
