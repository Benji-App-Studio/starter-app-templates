import SwiftData
import SwiftUI

/// One saved mix: its levels as small bars in each sound's hue, the name, what is in it, and play.
/// Tapping plays it on the mixer; tapping the mix that is playing pauses it.
struct SavedMixRow: View {
    let mix: SavedMix

    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var confirmsDelete = false
    @State private var notice: Notice?

    private var isPlayingThis: Bool { mixer.isPlaying && mixer.isCurrent(mix.sounds) }

    var body: some View {
        Button(action: play) {
            HStack(spacing: Theme.Spacing.md) {
                LevelBars(sounds: mix.sounds)

                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(mix.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(SoundLibrary.list(mix.sounds))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                    Text("Timer \(NightFormat.timer(mix.timerMinutes).lowercased())")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: isPlayingThis ? "pause.fill" : "play.fill")
                    .font(Theme.Typeface.callout)
                    .contentTransition(.symbolEffect(.replace.downUp.byLayer, options: .nonRepeating))
                    .foregroundStyle(isPlayingThis ? Theme.onAccent : Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(isPlayingThis ? Theme.accent : Theme.veil, in: .circle)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, Theme.Spacing.md)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isPlayingThis)
        .accessibilityLabel(mix.name)
        .accessibilityValue("\(SoundLibrary.list(mix.sounds)), timer \(NightFormat.timer(mix.timerMinutes))")
        .accessibilityHint(isPlayingThis ? "Pauses the mix" : "Plays this mix")
        .contextMenu {
            Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
        }
        // The context menu needs a long press; VoiceOver gets the same action in its Actions rotor.
        .accessibilityAction(named: "Delete") { confirmsDelete = true }
        .confirmationDialog("Delete “\(mix.name)”?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        } message: {
            Text("The sounds stay in the library; only the saved mix goes.")
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: isPlayingThis)
        .noticeAlert($notice)
    }

    private func play() {
        if isPlayingThis {
            mixer.pause()
            return
        }
        mixer.load(mix.sounds, timerMinutes: mix.timerMinutes)
        mixer.play()
        model.tab = .mix
    }

    private func delete() {
        context.delete(mix)
        do {
            try context.save()
        } catch {
            context.rollback()
            notice = Notice(title: "Could not delete", message: "“\(mix.name)” is still in your saved mixes. Try again.")
        }
    }
}
