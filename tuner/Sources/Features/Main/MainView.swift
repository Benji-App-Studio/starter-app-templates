import SwiftUI

/// The app: Tuner, Learn, Tools and Settings, in the reference's order without its AI chords tab.
/// Locked content anywhere opens the plans as a sheet.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Tuner", systemImage: "tuningfork", value: AppTab.tuner) {
                TunerView()
            }
            Tab("Learn", systemImage: "graduationcap.fill", value: AppTab.learn) {
                LearnView()
            }
            Tab("Tools", systemImage: "metronome.fill", value: AppTab.tools) {
                ToolsView()
            }
            Tab("Settings", systemImage: "gearshape.fill", value: AppTab.settings) {
                SettingsView()
            }
        }
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(item: $model.presentedPaywall) { _ in
            OfferView(onClose: { model.presentedPaywall = nil }, onDone: { model.presentedPaywall = nil })
        }
    }
}
