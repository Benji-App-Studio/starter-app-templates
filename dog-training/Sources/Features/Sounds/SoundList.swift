import SwiftUI

/// The Sounds section: Biscuit's bedroom at night, where he falls asleep once a sound plays, with the
/// sleep timer under him, and the five sounds in one card.
struct SoundList: View {
    @Environment(AppModel.self) private var model
    @Environment(SoundPlayer.self) private var player
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var changes = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                SceneStage(scenes: [.night], place: 0.5, pose: player.isPlaying ? .sleepy : .relax, size: 170)
                    .frame(height: Theme.Size.heroTile)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Calm, steady sound can help some dogs settle, mask street noise and nap. Keep the volume low and watch how your dog responds.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if player.current != nil {
                        SleepTimerPicker()
                            .transition(Unfold())
                    }
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            VStack(spacing: 0) {
                ForEach(SoothingSound.allCases) { sound in
                    if sound != SoothingSound.allCases.first {
                        Divider().overlay(Theme.hairline).padding(.leading, Theme.Size.lessonDisc + Theme.Spacing.sm)
                    }
                    SoundRow(sound: sound, isPlaying: player.current == sound && player.isPlaying,
                             isLocked: !sound.isFree && !model.entitled) { tap(sound) }
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        }
        .animation(Motion.reduced(Motion.unfold, reduceMotion: reduceMotion), value: player.current == nil)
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
