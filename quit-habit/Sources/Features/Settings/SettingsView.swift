import SwiftUI

/// Settings in the app's own form: old habits (they drive every figure), the daily reminder, then
/// the rows every template keeps: Theme, Status, Premium, Restore, Manage subscription, Terms,
/// Privacy, Rate, Contact, Version, plus Data and, in debug builds, Development.
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    Masthead(title: "Settings")
                    SettingsHabitsGroup()
                    SettingsRemindersGroup()
                    SettingsAppearanceGroup()
                    SettingsSubscriptionGroup()
                    SettingsAboutGroup()
                    SettingsDataGroup()
                    #if DEBUG
                    SettingsDevelopmentGroup()
                    #endif
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollEdgeEffectStyle(.hard, for: .top)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
