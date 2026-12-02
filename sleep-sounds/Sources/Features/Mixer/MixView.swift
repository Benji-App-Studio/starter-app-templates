import SwiftUI

/// The mixer: the mesh of the mixed sounds as the hero, the timer readout in it, play, and the
/// eight sounds. The mesh stays put while the controls scroll over the page.
struct MixView: View {
    @Environment(Mixer.self) private var mixer
    @Environment(AppModel.self) private var model
    @State private var sheet: MixSheet?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MixHeader(sheet: $sheet)
                TimerReadout { sheet = .timer }
                    .padding(.vertical, Theme.Spacing.xl)
                TransportControls(sheet: $sheet)
                SoundGrid()
                Text("Tap a sound to add it. Hold it, then drag up or down to set its level.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollIndicators(.hidden)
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
    }

    private func seedFromPlan() async {
        mixer.seed(sounds: NightPlanner.plan(for: model.answers).sounds, timerMinutes: model.timerMinutes)
    }
}
