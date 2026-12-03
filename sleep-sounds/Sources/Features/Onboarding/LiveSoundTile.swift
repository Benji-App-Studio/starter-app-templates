import SwiftUI

/// The real thing on the "Sleep sounds" page: rain plays through the mixer and the slider sets its level.
struct LiveSoundTile: View {
    @Environment(Mixer.self) private var mixer
    @State private var level = MixSound.defaultVolume

    private let sound = SoundLibrary.sound(.rain)
    private var isPlaying: Bool { mixer.isPlaying && mixer.volume(of: sound.id) != nil }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            SoundIcon(sound: sound, size: Theme.Size.mixerTile)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(sound.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onSky)
                Slider(value: $level, in: MixSound.minVolume...1)
                    .tint(Theme.moon)
                    .accessibilityLabel("\(sound.name) volume")
            }
            Button(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill", action: toggle)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .buttonStyle(DiscButtonStyle(diameter: Theme.Size.roundButton, fill: Theme.onSky, foreground: Theme.skyTop))
        }
        .padding(Theme.Spacing.md)
        .background(.black.opacity(0.35), in: .rect(cornerRadius: Theme.Radius.card))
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
