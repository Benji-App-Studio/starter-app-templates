import SwiftUI

/// "Tonight" and the mix's name, with the button that saves it.
struct MixHeader: View {
    @Environment(Mixer.self) private var mixer
    @Binding var sheet: MixSheet?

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

            RoundIconButton(title: "Save mix", systemImage: "bookmark") { sheet = .save }
                .disabled(!mixer.hasSounds)
                .opacity(mixer.hasSounds ? 1 : Theme.disabledOpacity)
        }
    }
}
