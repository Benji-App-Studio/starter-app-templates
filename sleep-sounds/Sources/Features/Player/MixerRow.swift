import SwiftUI

/// One sound in the mixer: its tile with a small x to take it out, its name, its level.
struct MixerRow: View {
    let sound: Sound
    @Environment(Mixer.self) private var mixer
    @State private var level: Double

    init(sound: Sound, level: Double) {
        self.sound = sound
        _level = State(initialValue: level)
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            SoundIcon(sound: sound, size: Theme.Size.mixerTile)
                .overlay(alignment: .topLeading) {
                    Button { mixer.toggle(sound.id) } label: {
                        Image(systemName: "xmark")
                            .font(Theme.Typeface.caption2.weight(.bold))
                            .foregroundStyle(Theme.onSky)
                            .frame(width: 20, height: 20)
                            .background(Theme.accent.opacity(0.85), in: .circle)
                            .overlay { Circle().strokeBorder(Theme.onSky.opacity(0.6), lineWidth: Theme.Stroke.hairline) }
                            // The visible badge stays small; the tap area is the full 44 points.
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .offset(x: -18, y: -18)
                    .accessibilityLabel("Remove \(sound.name)")
                }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(sound.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Slider(value: $level, in: MixSound.minVolume...1)
                    .accessibilityLabel("\(sound.name) volume")
            }
        }
        .onChange(of: level) { _, new in mixer.setVolume(sound.id, to: new) }
    }
}
