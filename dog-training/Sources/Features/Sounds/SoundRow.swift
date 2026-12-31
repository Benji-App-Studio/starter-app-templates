import SwiftUI

/// One sound: its sign on a soft disc, what it sounds like, and play or pause.
struct SoundRow: View {
    let sound: SoothingSound
    let isPlaying: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: sound.symbol)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(isPlaying ? Theme.onSkyInk : Theme.skyInk)
                    .frame(width: Theme.Size.lessonDisc, height: Theme.Size.lessonDisc)
                    .background(isPlaying ? Theme.skyInk : Theme.sky, in: .circle)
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
                if isLocked {
                    ProCrown()
                } else if isPlaying {
                    SoundWave()
                }
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.body.weight(.bold))
                    .foregroundStyle(isLocked ? Theme.muted : Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.Size.icon)
            }
            .padding(.vertical, Theme.Spacing.sm)
            .contentShape(.rect)
            .animation(Motion.quick, value: isPlaying)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(sound.title), \(sound.subtitle)")
        .accessibilityValue(isPlaying ? "Playing" : (isLocked ? "Included with a subscription" : ""))
        .accessibilityHint(isPlaying ? "Pauses" : "Plays")
        .accessibilityAddTraits(.isButton)
    }
}

/// Four bars that follow a slow wave while a sound plays. They stand still under Reduce Motion.
struct SoundWave: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 3) {
                ForEach(0..<4, id: \.self) { bar in
                    Capsule()
                        .frame(width: 3, height: 6 + 10 * (0.5 + 0.5 * sin(time * 2.4 + Double(bar) * 1.1)))
                }
            }
            .frame(height: 18)
        }
        .foregroundStyle(Theme.skyInk)
        .accessibilityHidden(true)
    }
}
