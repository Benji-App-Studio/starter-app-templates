import SwiftData
import SwiftUI

/// The profile sheet: the streak, settings, and everything the person has saved.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @Query private var days: [PracticeDay]
    @State private var showsPaywall = false
    @State private var practices = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if settings.state.tracksStreak {
                        StreakCard(days: days, goal: settings.state.streakGoal)
                            .listRowInsets(EdgeInsets())
                    }
                    if !model.entitled {
                        PremiumCard { showsPaywall = true }
                            .listRowInsets(EdgeInsets())
                    }
                    if settings.state.widgetReminder {
                        WidgetReminderCard()
                            .listRowInsets(EdgeInsets())
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

                Section("Settings") {
                    NavigationLink { SettingsView() } label: { Label("General", systemImage: "gearshape") }
                    NavigationLink { AppIconView() } label: { Label("App icon", systemImage: "app.badge") }
                    NavigationLink { RemindersView() } label: { Label("Reminders", systemImage: "bell") }
                    NavigationLink { WidgetsHelpView() } label: { Label("Home Screen widgets", systemImage: "square.grid.2x2") }
                }

                Section("Your affirmations") {
                    NavigationLink { FavoritesView() } label: { Label("Favorites", systemImage: "heart") }
                    NavigationLink { CollectionsView() } label: { Label("Collections", systemImage: "bookmark") }
                    NavigationLink { OwnAffirmationsView() } label: { Label("Your own affirmations", systemImage: "pencil.line") }
                    Button { practices = true } label: {
                        HStack {
                            Label("Practice", systemImage: "play")
                            Spacer()
                            Text("\(model.profile.practiceLength) lines")
                                .foregroundStyle(Theme.muted)
                        }
                        .contentShape(.rect)
                    }
                    NavigationLink { SearchView() } label: { Label("Search", systemImage: "magnifyingglass") }
                    NavigationLink { HistoryView() } label: { Label("History", systemImage: "clock.arrow.circlepath") }
                }
            }
            .profileList()
            .navigationTitle(AppConfig.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .paywallSheet(isPresented: $showsPaywall)
        .fullScreenCover(isPresented: $practices) {
            PracticeView()
        }
    }
}

extension View {
    /// The look every list in Profile shares.
    func profileList() -> some View {
        font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
    }
}
