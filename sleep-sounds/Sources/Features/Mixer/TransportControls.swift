import SwiftUI

/// Timer, play and clear, centred under the readout they belong to. Play also carries on a mix
/// a call or another app paused.
struct TransportControls: View {
    @Environment(Mixer.self) private var mixer
    @Binding var sheet: MixSheet?

    var body: some View {
        HStack(spacing: Theme.Spacing.xl) {
            RoundIconButton(title: "Timer, \(NightFormat.timer(mixer.timerMinutes))", systemImage: "timer") {
                sheet = .timer
            }

            Button(mixer.isPlaying ? "Pause" : "Play", systemImage: mixer.isPlaying ? "pause.fill" : "play.fill", action: togglePlayback)
                .labelStyle(.iconOnly)
                .font(.title)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .contentTransition(.symbolEffect(.replace.downUp.byLayer, options: .nonRepeating))
                .buttonStyle(DiscButtonStyle(diameter: Theme.Size.playButton, fill: Theme.accent, foreground: Theme.onAccent))
                .disabled(!mixer.hasSounds)
                .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
                .sensoryFeedback(.impact(weight: .medium), trigger: mixer.isPlaying)

            // No confirmation: Undo appears right under the controls.
            RoundIconButton(title: "Clear mix", systemImage: "trash", action: clearMix)
                .disabled(!mixer.hasSounds)
                .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
        }
        .frame(maxWidth: .infinity)
    }

    private func clearMix() {
        mixer.clear()
        AccessibilityNotification.Announcement("Mix cleared. Undo is under the play button.").post()
    }

    private func togglePlayback() {
        if mixer.isPlaying {
            mixer.pause()
        } else {
            mixer.play()
        }
    }
}
