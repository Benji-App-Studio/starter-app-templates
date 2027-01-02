import SwiftUI

/// The sound settings, used in the player's sheet and in Settings.
struct SoundChoices: View {
    @Environment(Profile.self) private var profile

    var body: some View {
        @Bindable var profile = profile
        CardGroup(title: "While you breathe") {
            ChoiceRow(options: Tone.allCases, title: \.title, selection: $profile.tone)
            Divider()
            Toggle("Say each step", isOn: $profile.voice).frame(minHeight: Theme.Size.tap)
            Divider()
            Toggle("Feel each second", isOn: $profile.vibration).frame(minHeight: Theme.Size.tap)
        }
        CardGroup(title: "Behind it") {
            ChoiceRow(options: Soundscape.allCases, title: \.title, selection: $profile.soundscape)
        }
    }
}
