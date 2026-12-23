import StoreKit
import SwiftData
import SwiftUI

/// The app: one full-screen card per affirmation, paged vertically. The topic pill, themes and
/// profile sit in the bottom corners; everything else is a sheet over the feed.
struct FeedView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @Environment(\.colorScheme) private var colorScheme
    @Query(sort: \Favorite.createdAt, order: .reverse) private var favorites: [Favorite]
    @Query(sort: \OwnAffirmation.createdAt, order: .reverse) private var own: [OwnAffirmation]
    @Query private var customThemes: [CustomTheme]
    @Query private var practiceDays: [PracticeDay]

    @State private var items: [FeedItem] = []
    @State private var page: Int? = 0
    /// The greeting is page 0 of the first session only.
    @State private var showsWelcome = false
    @State private var visited: Set<Int> = []
    @State private var sheet: FeedSheet?
    @State private var shared: SharedCard?
    @State private var writesOwn = false
    @State private var toast: Toast?
    @State private var blooms = 0
    @State private var showsCoach = false
    @State private var themeBeforeSheet = ""
    @State private var setUps = 0
    @State private var showsThemeBanner = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var lead: Int { showsWelcome ? 1 : 0 }
    private var pageCount: Int { lead + (items.isEmpty ? 1 : min(items.count * 40, 4000)) }
    private var currentPage: Int { page ?? 0 }
    private var onWelcome: Bool { showsWelcome && currentPage == 0 }
    private var favoriteIDs: Set<String> { Set(favorites.map(\.affirmationID)) }

    /// What decides the list. A change rebuilds the feed and returns to its first card.
    private var feedKey: [String] {
        let state = settings.state
        return [state.selection, state.mix.joined(separator: ","), state.mutedWords.joined(separator: ","),
                String(model.entitled), String(state.shuffleDay), String(own.count), String(describing: model.profile)]
    }

    var body: some View {
        ZStack {
            pages
            HeartBloom(trigger: blooms)
            chrome
            if showsThemeBanner {
                VStack {
                    ThemeChangedBanner(
                        onShare: {
                            showsThemeBanner = false
                            if let item = item(at: currentPage) { share(item, at: currentPage) }
                        },
                        onClose: { showsThemeBanner = false }
                    )
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.xs)
                    Spacer()
                }
                .transition(Motion.bannerTransition(reduceMotion: reduceMotion))
                .task {
                    try? await Task.sleep(for: .seconds(5))
                    showsThemeBanner = false
                }
            }

            if showsCoach {
                CoachOverlay(onClose: closeCoach) {
                    if let item = item(at: currentPage) { favorite(item) } else { closeCoach() }
                }
                    .transition(.opacity)
            }
        }
        .background(Color.black)
        .ignoresSafeArea(.keyboard)
        .toast($toast)
        .animation(Motion.quick, value: showsCoach)
        .animation(Motion.banner, value: showsThemeBanner)
        .sheet(item: $sheet, onDismiss: sheetClosed) { sheet in
            switch sheet {
            case .categories: CategoriesView()
            case .themes: ThemesView()
            case .profile: ProfileView()
            case .streak: StreakSheet()
            case .shareNudge(let item): ShareNudgeSheet { share(item) }
            case .trialStarted: TrialStartedSheet()
            }
        }
        .fullScreenCover(item: $shared) { card in
            ShareView(card: card)
        }
        .sheet(isPresented: $writesOwn) {
            OwnEditorSheet(existing: nil)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: favorites.count)
        .sensoryFeedback(.success, trigger: setUps)
        .onAppear(perform: start)
        .onChange(of: model.entitled) { _, _ in keepToPlan() }
        .onChange(of: feedKey) { _, _ in rebuild() }
        .onChange(of: page) { _, new in if let new { arrived(at: new) } }
        .onChange(of: settings.state.reminders) { _, _ in scheduleReminders() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { cameToFront() } }
    }

    // MARK: Pages

    private var pages: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(0..<pageCount, id: \.self) { index in
                    pageView(at: index)
                        .containerRelativeFrame([.horizontal, .vertical])
                        .id(index)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $page)
        .scrollIndicators(.hidden)
        .ignoresSafeArea()
    }

    /// The goal chip at the top and the three buttons at the bottom. Hidden on the welcome card.
    private var chrome: some View {
        VStack {
            if !settings.state.feedSetUp && !items.isEmpty {
                FavoriteGoalChip(count: min(favorites.count, FavoriteGoalChip.goal), lightText: theme(at: currentPage).lightText)
                    .transition(.opacity)
            }
            Spacer()
            FeedBottomBar(
                topic: settings.selectionTitle,
                // The empty card sits on the app's own paper, which follows light and dark.
                lightText: items.isEmpty ? colorScheme == .dark : theme(at: currentPage).lightText,
                onTopics: { sheet = .categories },
                onThemes: {
                    themeBeforeSheet = settings.state.themeChoice
                    sheet = .themes
                },
                onProfile: { sheet = .profile }
            )
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, Theme.Spacing.xs)
        .opacity(onWelcome ? 0 : 1)
        .allowsHitTesting(!onWelcome)
        .animation(Motion.screen, value: onWelcome)
        .animation(Motion.screen, value: settings.state.feedSetUp)
    }

    @ViewBuilder private func pageView(at index: Int) -> some View {
        if showsWelcome && index == 0 {
            WelcomeCard(theme: theme(at: 0), name: model.profile.trimmedName)
        } else if let item = item(at: index) {
            FeedPage(
                item: item,
                theme: theme(at: index),
                isFavorite: favoriteIDs.contains(item.id),
                showsHint: index - lead < 2 && !settings.state.feedSetUp,
                onShare: { share(item, at: index) },
                onFavorite: { toggleFavorite(item) },
                onDoubleTap: { favorite(item) }
            )
        } else {
            EmptyFeedCard(
                selection: settings.state.selection,
                onGeneral: { settings.state.selection = FeedSelection.general },
                onWrite: { writesOwn = true }
            )
        }
    }

    private func item(at index: Int) -> FeedItem? {
        guard !items.isEmpty, index >= lead else { return nil }
        return items[(index - lead) % items.count]
    }

    private func theme(at index: Int) -> CardTheme {
        settings.themeChoice.theme(at: max(index - lead, 0), custom: customThemes)
    }

    // MARK: Building the list

    private func start() {
        keepToPlan()
        showsWelcome = !settings.state.welcomeSeen
        settings.state.shuffleDay = today
        rebuild()
        trimHistory()
        scheduleReminders()
        offerTrialSheet()
    }

    /// Without Premium the feed falls back to what a free account can use: a free topic and a
    /// free theme. Runs at launch and when a subscription lapses.
    private func keepToPlan() {
        guard !model.entitled else { return }
        let selection = settings.state.selection
        let isFreeTopic = LibraryCategory.with(id: selection)?.isFree == true
        let isOpenToAll = [FeedSelection.general, FeedSelection.favorites, FeedSelection.own].contains(selection)
        if !isFreeTopic && !isOpenToAll {
            settings.state.selection = FeedSelection.general
        }
        if case .theme(let id) = settings.themeChoice, ThemeCatalog.theme(id: id)?.isFree == true { return }
        settings.state.themeChoice = ThemeChoice.theme(ThemeCatalog.defaultID).rawValue
    }

    /// Once, after a trial starts: on launch, or when the sheet that held the paywall closes.
    private func offerTrialSheet() {
        guard model.entitled, settings.state.trialStart != nil, !settings.state.trialSheetSeen, sheet == nil else { return }
        sheet = .trialStarted
    }

    private var today: Int {
        Int(Calendar.current.startOfDay(for: .now).timeIntervalSinceReferenceDate / 86_400)
    }

    private func rebuild() {
        if settings.state.welcomeSeen { showsWelcome = false }
        items = FeedBuilder.items(
            state: settings.state, profile: model.profile, entitled: model.entitled,
            favorites: favorites, own: own, day: settings.state.shuffleDay
        )
        visited = []
        page = 0
        arrived(at: 0)
    }

    private func cameToFront() {
        // A new day reshuffles the feed; the reminder queue is topped up every time.
        if settings.state.shuffleDay != today { settings.state.shuffleDay = today }
        scheduleReminders()
    }

    private func scheduleReminders() {
        let plan = settings.state.reminders
        let lines = items.prefix(200).map(\.text)
        Task { await Reminders.schedule(plan: plan, lines: lines) }
    }

    // MARK: Reading

    private func arrived(at index: Int) {
        if showsWelcome && index > 0 && !settings.state.welcomeSeen {
            settings.state.welcomeSeen = true
        }
        guard let item = item(at: index), visited.insert(index).inserted else { return }
        context.insert(SeenEntry(affirmationID: item.id, text: item.text))
        if settings.state.tracksStreak, Streaks.record(lines: 1, in: context) {
            dayCompleted()
        }
        if !settings.state.coachSeen && visited.count == 2 && sheet == nil {
            showsCoach = true
        }
    }

    private func dayCompleted() {
        let streak = Streaks.current(practiceDays) + (Streaks.doneToday(practiceDays) ? 0 : 1)
        let keptGoal = settings.state.streakGoal > 0 && streak == settings.state.streakGoal
        guard !settings.state.streakIntroSeen || keptGoal, sheet == nil, !showsCoach else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            if sheet == nil && shared == nil { sheet = .streak }
        }
    }

    private func trimHistory() {
        var descriptor = FetchDescriptor<SeenEntry>(sortBy: [SortDescriptor(\.seenAt, order: .reverse)])
        descriptor.fetchOffset = SeenEntry.limit
        for entry in (try? context.fetch(descriptor)) ?? [] {
            context.delete(entry)
        }
    }

    // MARK: Favorites and sharing

    private func toggleFavorite(_ item: FeedItem) {
        if let existing = favorites.first(where: { $0.affirmationID == item.id }) {
            context.delete(existing)
        } else {
            favorite(item)
        }
    }

    private func favorite(_ item: FeedItem) {
        closeCoach()
        guard !favoriteIDs.contains(item.id) else {
            blooms += 1
            return
        }
        context.insert(Favorite(affirmationID: item.id, text: item.text))
        blooms += 1
        let count = favorites.count + 1
        if !settings.state.feedSetUp && count >= FavoriteGoalChip.goal {
            settings.state.feedSetUp = true
            setUps += 1
            toast = Toast(symbol: "heart.fill", message: "Your feed is set up. Favorite more lines to shape it further.")
        } else if count == 2 && !settings.state.reviewAsked {
            settings.state.reviewAsked = true
            requestReview()
        } else if count == 3 && !settings.state.shareNudgeSeen {
            settings.state.shareNudgeSeen = true
            sheet = .shareNudge(item)
        }
    }

    private func closeCoach() {
        guard showsCoach || !settings.state.coachSeen else { return }
        showsCoach = false
        settings.state.coachSeen = true
    }

    private func share(_ item: FeedItem, at index: Int? = nil) {
        shared = SharedCard(item: item, theme: theme(at: index ?? currentPage))
    }

    private func sheetClosed() {
        if !themeBeforeSheet.isEmpty && themeBeforeSheet != settings.state.themeChoice {
            showsThemeBanner = !items.isEmpty
        }
        themeBeforeSheet = ""
        Task {
            try? await Task.sleep(for: .milliseconds(400))
            offerTrialSheet()
        }
    }
}
