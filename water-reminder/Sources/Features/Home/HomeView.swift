import SwiftData
import SwiftUI

/// The app's one main screen. The top fills the screen: streak and settings, today's amount, the
/// character filling with drinks, the drink carousel and a pill for tips or the running challenge.
/// Scrolling down shows today's tip, the challenges and the tips library.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(Rewards.self) private var rewards
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Query(sort: \Drink.loggedAt) private var drinks: [Drink]
    @Query(sort: \DayGoal.day) private var dayGoals: [DayGoal]
    @Query(filter: #Predicate<Beverage> { $0.enabled }, sort: \Beverage.order) private var beverages: [Beverage]

    @State private var path = NavigationPath()
    @State private var sheet: HomeSheet?
    /// A sheet waiting for the open one (usually the add sheet) to close.
    @State private var queued: HomeSheet?
    @State private var showsRemaining = false
    @State private var confetti = 0
    @State private var today = DayKey.key()

    private var goalMl: Int { settings.goalMl(answers: model.answers) }
    private var isPro: Bool { model.entitled }
    private var drinksByDay: [String: [Drink]] { Dictionary(grouping: drinks, by: \.day) }
    private var goalByDay: [String: Int] { Dictionary(dayGoals.map { ($0.day, $0.goalMl) }, uniquingKeysWith: { $1 }) }
    private var intake: DayIntake { DayIntake(drinks: drinksByDay[today] ?? [], goalMl: goalMl) }
    private var streak: Int { Streak.days(drinksByDay: drinksByDay, goalByDay: goalByDay, fallbackGoal: goalMl, today: today) }
    private var challengeState: ChallengeState? {
        guard let challenge = rewards.activeChallenge, let start = rewards.challengeStart else { return nil }
        return ChallengeJudge.state(challenge: challenge, start: start, today: today, drinksByDay: drinksByDay,
                                    goalByDay: goalByDay, fallbackGoal: goalMl)
    }
    private var animationsOn: Bool { settings.animations && !reduceMotion }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.section) {
                    top
                        .containerRelativeFrame(.vertical) { height, _ in height }
                    HomeFeed(
                        today: today, isPro: isPro,
                        onTip: open, onTipsLibrary: { sheet = .tipsLibrary },
                        onChallenge: openChallenge
                    )
                }
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .overlay { ConfettiBurst(trigger: confetti, enabled: settings.animations).ignoresSafeArea() }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .settings: SettingsView()
                case .history: HistoryView()
                }
            }
        }
        .sheet(item: $sheet, content: sheetContent)
        .onAppear(perform: refreshDay)
        .onChange(of: scenePhase) { _, phase in if phase == .active { refreshDay() } }
        .onChange(of: intake.isComplete) { _, complete in if complete { celebrate() } }
        .onChange(of: challengeState) { _, state in checkChallenge(state) }
        .onChange(of: sheet) { _, open in
            guard open == nil, let next = queued else { return }
            queued = nil
            Task {
                try? await Task.sleep(for: Motion.addLinger)
                sheet = next
            }
        }
        .task(id: drinks.last?.loggedAt) {
            await Reminders.sync(enabled: settings.remindersEnabled, schedule: settings.schedule, lastDrink: drinks.last?.loggedAt)
        }
        .haptic(.success, trigger: confetti, enabled: settings.haptics)
        .noticeAlert(Bindable(log).failure)
    }

    private var top: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack {
                StreakBadge(days: streak) { path.append(HomeRoute.history) }
                Spacer()
                RoundIconButton(systemImage: "water.waves", label: "Settings") { path.append(HomeRoute.settings) }
            }
            .padding(.horizontal, Theme.Spacing.md)

            AmountHeadline(intake: intake, unit: settings.unit, showsRemaining: $showsRemaining)
                .padding(.horizontal, Theme.Spacing.gutter)

            CritterFill(critter: rewards.activeCritter, bands: intake.bands, goalMl: goalMl,
                        isComplete: intake.isComplete, ripples: animationsOn)
                .frame(maxWidth: Theme.Size.heroCharacter, maxHeight: .infinity)
                .padding(.horizontal, Theme.Spacing.section)
                .padding(.vertical, Theme.Spacing.xs)
                .overlay(alignment: .bottomLeading) {
                    if intake.isComplete {
                        CelebrateChip(critter: rewards.activeCritter) { sheet = .celebrate }
                            .padding(.leading, Theme.Spacing.md)
                            .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    }
                }
                .animation(Motion.step, value: intake.isComplete)

            BeverageCarousel(critter: rewards.activeCritter, beverages: beverages, isPro: isPro,
                             onCritter: { sheet = .collection }, onBeverage: open)

            bottomPill
                .padding(.bottom, Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.xxs)
    }

    @ViewBuilder private var bottomPill: some View {
        if let challenge = rewards.activeChallenge {
            BottomPill(title: challenge.title, trailing: challengePillText, tint: Color(light: challenge.color, dark: challenge.color).opacity(0.18)) {
                Image(decorative: challenge.critter.imageName).resizable().scaledToFit().frame(width: 30, height: 30)
            } action: {
                sheet = .challengeProgress
            }
        } else {
            let tips = TipCatalog.today(today)
            BottomPill(title: "Today's tips", trailing: "", tint: Theme.lime, ink: Theme.limeInk) {
                CountChip(done: tips.filter(rewards.isRead).count, total: tips.count, tint: Theme.limeChip)
            } action: {
                open(tips.first { !rewards.isRead($0) } ?? tips[0])
            }
        }
    }

    private var challengePillText: String {
        switch challengeState {
        case .running(let day, let todayDone): "\(ChallengeCatalog.days - day + (todayDone ? 0 : 1))d left"
        case .missed: "Missed"
        case .finished: "Done!"
        case nil: ""
        }
    }

    @ViewBuilder private func sheetContent(_ sheet: HomeSheet) -> some View {
        switch sheet {
        case .addDrink(let beverage):
            AddDrinkSheet(beverage: beverage, unit: settings.unit, hapticsOn: settings.haptics) { amount in
                log.pour(amount, of: beverage, goalMl: goalMl, context: context)
            }
            .presentationDetents([.large])
            .presentationCornerRadius(Theme.Radius.sheet)
        case .collection:
            CollectionSheet(today: today, goalMet: intake.isComplete, isPro: isPro, onPaywall: showPaywall, onCollected: collected)
                .presentationCornerRadius(Theme.Radius.sheet)
        case .tip(let tip):
            TipStoryView(tip: tip)
        case .tipsLibrary:
            TipsLibraryView(today: today, isPro: isPro, onPaywall: showPaywall)
                .presentationCornerRadius(Theme.Radius.sheet)
        case .challenge(let challenge):
            ChallengeDetailView(challenge: challenge, isRunning: rewards.activeChallenge?.id == challenge.id,
                                otherRunning: rewards.activeChallenge != nil && rewards.activeChallenge?.id != challenge.id) {
                startChallenge(challenge)
            }
        case .challengeProgress:
            if let challenge = rewards.activeChallenge, let start = rewards.challengeStart {
                ChallengeProgressView(challenge: challenge, start: start, today: today, state: challengeState,
                                      drinksByDay: drinksByDay, goalByDay: goalByDay, fallbackGoal: goalMl)
                    .presentationCornerRadius(Theme.Radius.sheet)
            }
        case .challengeStarted(let challenge):
            ChallengeStartedView(challenge: challenge)
        case .challengeFinished(let challenge):
            ChallengeFinishedView(challenge: challenge)
        case .paywall:
            PaywallView(onClose: { self.sheet = nil })
        case .celebrate:
            CelebrateSheet(critter: rewards.activeCritter, intake: intake, unit: settings.unit,
                           drinks: drinksByDay[today] ?? [])
                .presentationCornerRadius(Theme.Radius.sheet)
        case .rating(let critter):
            RatingAskView(critter: critter)
        }
    }

    private func open(_ beverage: Beverage) {
        sheet = !isPro && !beverage.free ? .paywall : .addDrink(beverage)
    }

    private func open(_ tip: Tip) {
        let freeToday = TipCatalog.today(today).contains { $0.id == tip.id }
        sheet = isPro || freeToday || rewards.isRead(tip) ? .tip(tip) : .paywall
    }

    private func openChallenge(_ challenge: Challenge) {
        sheet = rewards.activeChallenge?.id == challenge.id ? .challengeProgress : .challenge(challenge)
    }

    private func startChallenge(_ challenge: Challenge) {
        guard isPro else {
            sheet = .paywall
            return
        }
        rewards.start(challenge, today: today)
        sheet = .challengeStarted(challenge)
    }

    private func showPaywall() {
        sheet = .paywall
    }

    private func collected(_ critter: Critter) {
        guard !rewards.askedForRating else { return }
        rewards.askedForRating = true
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            sheet = .rating(critter)
        }
    }

    private func refreshDay() {
        today = DayKey.key()
        BeverageLibrary.seedIfNeeded(context: context)
    }

    private func celebrate() {
        guard rewards.celebratedDay != today else { return }
        rewards.celebratedDay = today
        confetti += 1
    }

    private func checkChallenge(_ state: ChallengeState?) {
        guard case .finished = state, let challenge = rewards.activeChallenge else { return }
        rewards.finishChallenge()
        if sheet == nil { sheet = .challengeFinished(challenge) } else { queued = .challengeFinished(challenge) }
    }
}
