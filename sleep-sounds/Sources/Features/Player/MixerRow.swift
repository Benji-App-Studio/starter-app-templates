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
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Theme.background)
                            .frame(width: 20, height: 20)
                            .background(Theme.ink, in: .circle)
                    }
                    .buttonStyle(PressStyle())
                    .offset(x: -14, y: -14)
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
