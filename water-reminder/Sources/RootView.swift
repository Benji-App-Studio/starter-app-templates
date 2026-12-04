import SwiftData
import SwiftUI

/// Picks the one screen the app shows: onboarding, then the soft paywall once, then Home.
/// Screens never navigate to each other at this level; they change `AppModel` and this view crossfades.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView { model.paywallSeen = true }
                    .transition(.opacity)
            case .app:
                HomeView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .fontDesign(.rounded)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .onAppear { BeverageLibrary.seedIfNeeded(context: context) }
        // Runs at launch (so reminders survive a reinstall) and whenever a reminder setting changes.
        // It never asks for permission; without it nothing is scheduled.
        .task(id: settings.reminderState) { await sync() }
        // Notifications may have been allowed in the Settings app while away: schedule them now.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await sync() }
        }
        // A purchase (or restore) went through.
        .haptic(.success, trigger: model.entitled, enabled: settings.haptics) { old, new in !old && new }
    }

    private func sync() async {
        var descriptor = FetchDescriptor<Drink>(sortBy: [SortDescriptor(\.loggedAt, order: .reverse)])
        descriptor.fetchLimit = 1
        let last = try? context.fetch(descriptor).first?.loggedAt
        await Reminders.sync(enabled: settings.remindersEnabled, schedule: settings.schedule, lastDrink: last)
    }
}
