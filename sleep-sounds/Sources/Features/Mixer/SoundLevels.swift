import SwiftUI

/// A plain slider for each sound in the mix, the visible way to set levels without the hold and
/// drag on the discs. Both stay in step. With nothing in the mix, the place the sliders take is
/// the night onboarding planned, one tap from being loaded.
struct SoundLevels: View {
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model

    private var plan: NightPlan { NightPlanner.plan(for: model.answers) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(mixer.hasSounds ? "Levels" : "Nothing in the mix")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .accessibilityAddTraits(.isHeader)
            if mixer.hasSounds {
                ForEach(mixer.sounds, id: \.id) { entry in
                    LevelSliderRow(sound: SoundLibrary.sound(entry.id), volume: entry.volume) { level in
                        mixer.setVolume(entry.id, to: level)
                    }
                }
                .transition(.opacity)
            } else if !plan.sounds.isEmpty {
                SlotRow(title: "Start from your night", detail: planDetail, action: loadPlan) {
                    MixTile(sounds: plan.sounds)
                }
                .transition(.opacity)
            }
        }
    }

    /// "Rain + Brown noise, fades out after 45 min"
    private var planDetail: String {
        "\(plan.title), \(NightFormat.ending(model.timerMinutes))"
    }

    private func loadPlan() {
        mixer.load(plan.sounds, timerMinutes: model.timerMinutes)
    }
}
