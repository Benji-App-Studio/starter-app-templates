import SwiftUI

/// The mixer: the mesh of the mixed sounds as the hero, the timer readout in it, play, the eight
/// sounds and a slider per sound in the mix. The mesh stays put while the controls scroll over it.
struct MixView: View {
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @State private var sheet: MixSheet?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MixHeader(sheet: $sheet)
                TimerReadout { sheet = .timer }
                    .padding(.vertical, Theme.Spacing.xl)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    TransportControls(sheet: $sheet)
                    MixNotice()
                }
                SoundGrid()
                SoundLevels()
                Text("Tap a sound to add or remove it. To set its level, use its slider, or hold the sound and drag up or down.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.hard, for: .top)
        .animation(Motion.step, value: mixer.hasSounds)
        .background(alignment: .top) {
            NightMesh(hues: mixer.sounds.map { SoundLibrary.sound($0.id).hue })
                .containerRelativeFrame(.vertical) { length, _ in length * Theme.Proportion.mesh }
                .ignoresSafeArea()
        }
        .background(Theme.background)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .timer:
                TimerSheet(target: .tonight, initialMinutes: mixer.timerMinutes)
            case .save:
                SaveMixSheet()
            }
        }
        .task(seedFromPlan)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { mixer.endLapsedHold() }
        }
    }

    private func seedFromPlan() async {
        mixer.seed(sounds: NightPlanner.plan(for: model.answers).sounds, timerMinutes: model.timerMinutes)
    }
}
