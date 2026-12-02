import SwiftUI

/// Settings in the app's own form instead of a stock grouped list: a Manrope masthead, the habit
/// panel (what the counter counts and what that adds up to in a year), then flat groups of rows
/// every template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact,
/// Version, plus Data and, in debug builds, Development.
struct SettingsView: View {
    @State private var sheet: SettingsSheet?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        Masthead(title: "Settings")
                        HabitPanel(onPick: open)
                    }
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
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $sheet) { sheet in
                SettingsPicker(sheet: sheet)
            }
        }
    }

    private func open(_ sheet: SettingsSheet) {
        self.sheet = sheet
    }
}
