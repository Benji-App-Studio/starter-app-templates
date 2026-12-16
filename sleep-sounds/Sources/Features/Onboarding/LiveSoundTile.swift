import SwiftUI

/// The real thing on the "Best sleep sounds" page: the sand tile plays the campfire through the
/// mixer when tapped, and the slider sets its level.
struct LiveSoundTile: View {
    @Environment(Mixer.self) private var mixer
    @State private var level = MixSound.defaultVolume

    private let sound = SoundLibrary.sound(.campfire)
    private var isPlaying: Bool { mixer.isPlaying && mixer.volume(of: sound.id) != nil }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button(action: toggle) {
                SoundIcon(sound: sound, size: 64)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onSky, Theme.skyTop)
                            .contentTransition(.symbolEffect(.replace))
                            .offset(x: 6, y: 6)
                            .accessibilityHidden(true)
                    }
                    .shadow(color: Theme.moon.opacity(isPlaying ? 0.6 : 0), radius: 14)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isPlaying ? "Pause \(sound.name)" : "Play \(sound.name)")
            Slider(value: $level, in: MixSound.minVolume...1)
                .tint(Theme.accent)
                .accessibilityLabel("\(sound.name) volume")
        }
        .animation(Motion.quick, value: isPlaying)
        .onChange(of: level) { _, new in mixer.setVolume(sound.id, to: new) }
    }

    private func toggle() {
        if isPlaying {
            mixer.pause()
        } else {
            mixer.load([MixSound(id: sound.id, volume: level)], timerMinutes: nil)
            mixer.title = sound.name
            mixer.play()
        }
    }
}
