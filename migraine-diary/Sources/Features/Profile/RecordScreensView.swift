import SwiftUI

/// Which log screens to show. Time and pain always stay.
struct RecordScreensView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List {
            Section {
                ForEach(LogStep.allCases) { step in
                    ScreenToggleRow(step: step)
                }
            } footer: {
                Text("Time and pain are always asked. Turned-off screens are skipped when you log; what you already recorded stays.")
            }
        }
        .navigationTitle("Recording screens")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, Theme.Size.tabBar + Theme.Spacing.xl, for: .scrollContent)
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: model.hiddenSteps)
    }
}
