import SwiftUI

/// A plain slider for each sound in the mix, the visible way to set levels without the hold and
/// drag on the discs. Both stay in step.
struct SoundLevels: View {
    @Environment(Mixer.self) private var mixer

    var body: some View {
        if mixer.hasSounds {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Levels")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .accessibilityAddTraits(.isHeader)
                ForEach(mixer.sounds, id: \.id) { entry in
                    LevelSliderRow(sound: SoundLibrary.sound(entry.id), volume: entry.volume) { level in
                        mixer.setVolume(entry.id, to: level)
                    }
                }
            }
            .transition(.opacity)
        }
    }
}
