import SwiftData
import SwiftUI

/// One body of water from the first page to the last. Pages come and go around it: Days, Friends and Me lie behind
/// it, the words, cups and buttons are in front.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(Rewards.self) private var rewards
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var drinks: [Drink]
    @Query private var goals: [DayGoal]
    @State private var water = WaterBody()
    @State private var clock = DayClock()
    @State private var navigator = Navigator()
    @State private var desk = PourDesk()

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var showsPlans: Bool { model.stage == .paywall || navigator.priceReason != nil }
    private var isInApp: Bool { model.stage == .app && navigator.priceReason == nil }

    var body: some View {
        @Bindable var navigator = navigator
        @Bindable var log = log
        let book = DayBook(drinks: drinks, goals: goals, goalMl: goalMl)
        GeometryReader { box in
            let layout = TodayLayout(height: box.size.height + box.safeAreaInsets.top + box.safeAreaInsets.bottom,
                                     safeTop: box.safeAreaInsets.top, safeBottom: box.safeAreaInsets.bottom)
            ZStack(alignment: .bottom) {
                Theme.air.ignoresSafeArea()
                if isInApp, navigator.page != .today { SidePages(book: book) }
                WaterScene(water: water).allowsHitTesting(!isInApp || navigator.page == .today)
                front(book, layout)
            }
            .onChange(of: navigator.page) { _, page in settle(page, layout) }
            .onChange(of: isInApp) { if isInApp { settle(navigator.page, layout) } else { water.showsFriend = true } }
        }
        .ignoresSafeArea(.keyboard)
        .sheet(item: $navigator.sheet) { SheetHost(sheet: $0, book: book, desk: desk) }
        .noticeAlert($log.failure)
        .task(id: navigator.sheet == nil) {
            // Under an open sheet the water rests.
            guard navigator.sheet != nil else { return water.isHidden = false }
            try? await Task.sleep(for: .milliseconds(600))
            if !Task.isCancelled { water.isHidden = true }
        }
        .environment(water)
        .environment(clock)
        .environment(navigator)
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.accent)
        .onAppear {
            BeverageLibrary.seedIfNeeded(context: context)
            updateMotion()
            if model.onboardingDone { water.show(rewards.activeCritter) }
        }
        .onChange(of: reduceMotion) { updateMotion() }
        .onChange(of: settings.animations) { updateMotion() }
        .onChange(of: scenePhase) { if scenePhase == .active { clock.look() } }
        .task { await clock.run() }
        .task(id: reminderKey(book)) {
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, model.onboardingDone else { return }
            await Reminders.sync(settings.reminderState, lastDrink: book.lastDrink, isFullToday: book.isMet(clock.today, today: clock.today))
        }
    }

    @ViewBuilder private func front(_ book: DayBook, _ layout: TodayLayout) -> some View {
        switch model.stage {
        case .onboarding:
            OnboardingView(book: book, layout: layout, desk: desk).transition(.opacity)
        case .paywall, .app:
            if showsPlans {
                PlansView(reason: navigator.priceReason ?? .general, layout: layout, onClose: closePlans)
                    .transition(.opacity)
            } else {
                ZStack(alignment: .bottom) {
                    if navigator.page == .today {
                        TodayView(book: book, layout: layout, desk: desk)
                            .transition(.identity)
                    }
                    TabBar(tab: navigator.tab) { navigator.go($0, water: water) }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, layout.barLift)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    /// Today tells the water its own height. Behind the other pages it is a puddle under the tab bar.
    private func settle(_ page: Tab, _ layout: TodayLayout) {
        water.showsFriend = page == .today
        if page != .today {
            // Undo belongs to Today: on another page that drink can be changed or deleted.
            desk.forget()
            water.stand(at: layout.height - layout.safeBottom - layout.barLift - Theme.Size.tabBar - 20)
        }
    }

    private func closePlans() {
        if navigator.priceReason != nil { navigator.closePrice(water: water) }
        guard model.stage == .paywall else { return }
        Task {
            await water.flood()
            withAnimation(Motion.quick) { model.paywallSeen = true }
        }
    }

    private func updateMotion() { water.isMoving = !reduceMotion && settings.animations }

    private struct ReminderKey: Equatable {
        let state: ReminderState
        let lastDrink: Date?
        let isFull: Bool
        let today: String
        let isStarted: Bool
    }

    private func reminderKey(_ book: DayBook) -> ReminderKey {
        ReminderKey(state: settings.reminderState, lastDrink: book.lastDrink, isFull: book.isMet(clock.today, today: clock.today),
                    today: clock.today, isStarted: model.onboardingDone)
    }
}
