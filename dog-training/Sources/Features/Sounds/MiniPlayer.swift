import SwiftUI

/// The floating bar over the tab bar while a sound is on: its name, play or pause, and stop.
struct MiniPlayer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(SoundPlayer.self) private var player

    var body: some View {
        if let sound = player.current {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: sound.symbol)
                    .foregroundStyle(Theme.skyInk)
                    .symbolEffect(.variableColor.iterative, isActive: player.isPlaying && !reduceMotion)
                VStack(alignment: .leading, spacing: 0) {
                    Text(sound.title)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    if let endsAt = player.endsAt {
                        Text("Stops at \(endsAt.formatted(date: .omitted, time: .shortened))")
                            .font(Theme.Typeface.small)
                            .foregroundStyle(Theme.muted)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentTransition(.symbolEffect(.replace))
                }
                .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
                Button { player.stop() } label: {
                    Image(systemName: "xmark")
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .accessibilityLabel("Stop")
            }
            .foregroundStyle(Theme.ink)
            .padding(.leading, Theme.Spacing.lg)
            .padding(.trailing, Theme.Spacing.xs)
            .frame(height: Theme.Size.miniPlayer)
            .glassEffect(.regular, in: .capsule)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }
}
