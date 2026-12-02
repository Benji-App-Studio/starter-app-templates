import SwiftUI

/// The eight sounds in two rows of four.
struct SoundGrid: View {
    @Environment(Mixer.self) private var mixer

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 4)

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
            ForEach(SoundLibrary.all) { sound in
                SoundDisc(
                    sound: sound,
                    volume: mixer.volume(of: sound.id),
                    onToggle: { mixer.toggle(sound.id) },
                    onVolume: { mixer.setVolume(sound.id, to: $0) }
                )
            }
        }
    }
}
