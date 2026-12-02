import SwiftUI

/// Picks the one screen the app shows: onboarding, then the hard paywall until entitled, then the app.
/// Screens never navigate to each other; they change `AppModel` and this view crossfades.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings

    var body: some View {
        ZStack {
            switch model.stage {
            case .onboarding:
                OnboardingView()
                    .transition(.opacity)
            case .paywall:
                PaywallView()
                    .transition(.opacity)
            case .app:
                MainView()
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.stage)
        .fontDesign(.rounded)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        // Runs at launch (so reminders survive a reinstall) and whenever a reminder setting changes.
        // It never asks for permission; without it nothing is scheduled.
        .task(id: settings.reminderState) {
            await Reminders.sync(enabled: settings.remindersEnabled, schedule: settings.schedule)
        }
    }
}
