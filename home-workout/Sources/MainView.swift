import SwiftUI

/// The app after onboarding: Today, Plans, Progress and Settings.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Today", systemImage: "bolt.heart", value: AppModel.Tab.today) {
                TodayView()
            }
            Tab("Plans", systemImage: "list.bullet.rectangle", value: AppModel.Tab.plans) {
                PlansView()
            }
            Tab("Progress", systemImage: "heart.text.square", value: AppModel.Tab.progress) {
                ProgressScreen()
            }
            Tab("Settings", systemImage: "gearshape", value: AppModel.Tab.settings) {
                SettingsView()
            }
        }
    }
}
