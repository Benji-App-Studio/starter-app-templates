import SwiftUI

/// The Sounds section: a short note, then the sounds as a two-column grid of colour tiles, and a
/// sleep timer while one plays.
struct SoundList: View {
    @Environment(AppModel.self) private var model
    @Environment(SoundPlayer.self) private var player
    @State private var changes = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Mascot(pose: .sleepy, size: Theme.Size.thumb)
                Text("Calm, steady sound can help some dogs settle, mask street noise and nap. Keep the volume low and watch how your dog responds.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .card()
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(SoothingSound.allCases) { sound in
                    SoundTile(sound: sound, isPlaying: player.current == sound && player.isPlaying,
                              isLocked: !sound.isFree && !model.entitled) {
                        tap(sound)
                    }
                }
            }
            if player.current != nil {
                SleepTimerPicker()
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: player.current)
        .sensoryFeedback(.selection, trigger: changes)
    }

    private func tap(_ sound: SoothingSound) {
        guard sound.isFree || model.entitled else {
            model.presentPaywall()
            return
        }
        changes += 1
        if player.current == sound { player.toggle() } else { player.play(sound) }
    }
}
