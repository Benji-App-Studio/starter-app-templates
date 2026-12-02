import SwiftUI

/// The eight sounds in two rows of four; four rows of two at the largest text sizes, so the
/// names stay whole.
struct SoundGrid: View {
    @Environment(Mixer.self) private var mixer
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4)
    }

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
