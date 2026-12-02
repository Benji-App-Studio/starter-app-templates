import SwiftData
import SwiftUI

/// "Tonight" and the mix's name, with the button that saves it. The bookmark fills once a saved
/// mix holds these sounds and this timer, so saving shows where it went.
struct MixHeader: View {
    @Environment(Mixer.self) private var mixer
    @Query private var savedMixes: [SavedMix]
    @Binding var sheet: MixSheet?

    private var isSaved: Bool {
        mixer.hasSounds && savedMixes.contains {
            $0.timerMinutes == mixer.timerMinutes && MixSound.sameSounds($0.sounds, mixer.sounds)
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Tonight")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink.secondary)
                Text(mixer.hasSounds ? SoundLibrary.describe(mixer.sounds) : "Pick a sound to begin")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .contentTransition(.opacity)
                    .animation(Motion.step, value: mixer.sounds.map(\.id))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            RoundIconButton(title: "Save mix", systemImage: isSaved ? "bookmark.fill" : "bookmark") { sheet = .save }
                .contentTransition(.symbolEffect(.replace))
                .disabled(!mixer.hasSounds)
                .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
                .accessibilityValue(isSaved ? "Saved" : "")
        }
    }
}
