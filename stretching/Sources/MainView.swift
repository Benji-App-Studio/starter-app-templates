import SwiftUI

/// The app after onboarding: Home, Classes, Programs, Activity and Search. Your profile sits behind
/// the avatar in every tab's header and Settings behind the gear.
struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.tab) {
            Tab("Home", systemImage: "house", value: AppModel.Tab.home) {
                TabStack { HomeView(isWaiting: model.stage != .app) }
            }
            Tab("Classes", systemImage: "figure.flexibility", value: AppModel.Tab.classes) {
                TabStack { ClassesView() }
            }
            Tab("Programs", systemImage: "calendar", value: AppModel.Tab.programs) {
                TabStack { ProgramsView() }
            }
            Tab("Activity", systemImage: "chart.bar", value: AppModel.Tab.activity) {
                TabStack { ActivityView() }
            }
            Tab("Search", systemImage: "magnifyingglass", value: AppModel.Tab.search, role: .search) {
                TabStack { SearchView() }
            }
        }
        .overlay(alignment: .bottom) { ToastView() }
        .modifier(ReminderPlanner())
        .sheet(isPresented: $model.showsProfile) { ProfileView() }
        .sheet(isPresented: $model.showsSettings) { SettingsView() }
    }
}
