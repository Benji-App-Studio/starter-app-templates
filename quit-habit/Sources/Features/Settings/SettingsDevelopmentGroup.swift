#if DEBUG
import SwiftData
import SwiftUI

/// Debug builds only: load sample data to see every screen filled, or reset to the first launch.
struct SettingsDevelopmentGroup: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Celebrations.self) private var celebrations
    @Environment(CloudCurtain.self) private var curtain
    @Environment(\.modelContext) private var context
    @State private var confirmsReset = false
    @State private var loadedSample = 0
    @State private var notice: Notice?

    var body: some View {
        SettingsGroup(title: "Development") {
            SettingsButtonRow(symbol: "square.stack.3d.up", title: "Load sample data", accessory: nil, action: loadSample)
            SettingsButtonRow(symbol: "arrow.counterclockwise", title: "Reset app", accessory: nil, isDestructive: true, showsDivider: false, action: askReset)
                .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                    Button("Reset", role: .destructive, action: resetApp)
                } message: {
                    Text("Clears onboarding, every logged row and the mock subscription.")
                }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.success, trigger: loadedSample)
    }

    private func loadSample() {
        do {
            model.profile.quitDate = try DataStore.loadSample(in: context)
            // A month of goals is history, not news.
            model.markGoalsSeen(in: context)
            celebrations.clear()
            loadedSample += 1
        } catch {
            notice = Notice(title: "Sample data did not load", message: DataStore.saveFailedMessage)
        }
    }

    private func askReset() {
        confirmsReset = true
    }

    private func resetApp() {
        curtain.change {
            try? DataStore.clearAll(in: context)
            celebrations.clear()
            store.resetMock()
            model.reset()
        }
    }
}
#endif
