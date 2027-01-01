import SwiftData
import SwiftUI

/// Picks the one page the app shows: the first run, then the price page once, then the app. The price
/// page is soft: closing it opens the app, and Pro features raise it again through
/// `AppModel.paywallRequest`. Pages never open each other; they change `AppModel`.
///
/// When the page changes, its words go first. Then the next page comes, and the sheet on the press
/// moves over to it (`Arrival`), so the three feel like one place.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context
    @State private var shown: AppModel.Stage
    @State private var isLeaving = false

    init(stage: AppModel.Stage) {
        _shown = State(initialValue: stage)
    }

    var body: some View {
        @Bindable var model = model
        ZStack {
            Theme.background.ignoresSafeArea()
            switch shown {
            case .onboarding: OnboardingView().transition(pageTransition)
            case .paywall: PaywallView(feature: .everything, isFirstRun: true) { model.paywallSeen = true }.transition(pageTransition)
            case .app: MainView().transition(pageTransition)
            }
        }
        .environment(\.isLeaving, isLeaving)
        .onChange(of: model.stage) { _, next in turn(to: next) }
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { refresh() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refresh() }
        .sheet(item: $model.paywallRequest) { feature in
            PaywallView(feature: feature) { model.paywallRequest = nil }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { model.paywallRequest = nil }
        }
        .sensoryFeedback(trigger: model.entitled) { old, new in !old && new ? .success : nil }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
    }

    private var pageTransition: AnyTransition { reduceMotion ? .opacity : .identity }

    private func turn(to next: AppModel.Stage) {
        guard !reduceMotion else {
            withAnimation(Motion.fade) { shown = next }
            return
        }
        isLeaving = true
        Task {
            try? await Task.sleep(for: .milliseconds(280))
            shown = model.stage
            isLeaving = false
        }
    }

    /// A new day, a new time zone, or a reminder that is no longer needed.
    private func refresh() {
        model.renewToday()
        HabitActions.repairDays(in: context)
        ReminderScheduler.refresh(from: context)
    }
}
