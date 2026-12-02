import SwiftData
import SwiftUI

/// Saved mixes: one tap starts the same night again. While tonight's mix is not saved, the first
/// place on the page is an empty slot for it, so the screen always shows where a mix would go.
struct SavedView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Query(sort: \SavedMix.createdAt, order: .reverse) private var mixes: [SavedMix]
    @State private var savesTonight = false

    private var tonightIsSaved: Bool {
        mixes.contains { $0.holds(mixer.sounds, timerMinutes: mixer.timerMinutes) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ScreenTitle(title: "Saved mixes")
                if mixer.hasSounds, !tonightIsSaved {
                    SlotRow(
                        title: "Save tonight's mix",
                        detail: "\(SoundLibrary.describe(mixer.sounds)), \(NightFormat.ending(mixer.timerMinutes))",
                        action: saveTonight
                    ) {
                        MixTile(sounds: mixer.sounds)
                    }
                } else if mixes.isEmpty {
                    SlotRow(title: "Build a mix to keep", detail: "Pick sounds on the mixer, then save them here", action: openMixer) {
                        MixTile(sounds: [])
                    }
                }
                if mixes.isEmpty {
                    Text("A saved mix starts the same night again with one tap: the same sounds, levels and timer.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(mixes) { mix in
                                SavedMixRow(mix: mix)
                                Divider().overlay(Theme.hairline)
                            }
                        }
                        Text("Hold a mix to delete it.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.step, value: tonightIsSaved)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .sheet(isPresented: $savesTonight) {
            SaveMixSheet()
        }
    }

    private func saveTonight() {
        savesTonight = true
    }

    private func openMixer() {
        model.tab = .mix
    }
}
