import SwiftData
import SwiftUI

/// The app after onboarding: a header that stands still, the pages of the five tabs sliding under it, and
/// the tab bar floating over them. Everything deeper is pushed over all three.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @State private var navigator = Navigator()

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    var body: some View {
        NavigationStack(path: $navigator.path) {
            TabStrip(profile: profile, babies: babies)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(for: Page.self) { PageView(page: $0, profile: profile) }
        }
        .sheet(item: $navigator.sheet, onDismiss: settle) {
            SheetView(sheet: $0, profile: profile)
                // Also behind the keyboard and its bar.
                .presentationBackground(Theme.background)
        }
        .onChange(of: navigator.quickSaves) { settle() }
        .environment(navigator)
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            newDay()
            ReminderScheduler.refresh(context: context, model: model)
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification) { newDay() }
        }
    }

    /// History follows when it stood on the day that just ended.
    private func newDay() {
        let stoodOnToday = navigator.day == model.today
        model.refreshToday()
        if stoodOnToday { navigator.day = model.today }
    }

    /// What waited for the sheet to go: the news of the trial, a birth, and the new entry's way into the nest.
    private func settle() {
        if model.announcesTrial {
            model.announcesTrial = false
            navigator.sheet = .trialStarted
            return
        }
        if let birth = navigator.birth {
            navigator.birth = nil
            birth.baby.name = birth.name
            birth.baby.birthDate = birth.date
            birth.baby.isBorn = true
            try? context.save()
            ReminderScheduler.refresh(context: context, model: model)
        }
        guard model.fresh != nil else { return }
        if navigator.tab == .activity, navigator.path.isEmpty { navigator.landings += 1 } else { model.fresh = nil }
    }
}
