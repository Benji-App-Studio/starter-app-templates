import SwiftData
import SwiftUI

/// Today's cards on top, then folders, then the decks as boxes on shelves.
struct HomeView: View {
    @Environment(\.tabBarRoom) private var tabBarRoom
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Deck> { !$0.isArchived }, sort: \Deck.sortIndex) private var decks: [Deck]
    @Query(sort: \Folder.sortIndex) private var folders: [Folder]
    @Query private var reviews: [ReviewLog]
    @State private var sheet: HomeSheet?
    @State private var pendingArchive: Deck?
    @State private var pendingDelete: Deck?
    @State private var importing = false
    @State private var notice: Notice?
    @Namespace private var zoom

    private var looseDecks: [Deck] { decks.filter { $0.folder == nil } }
    private var isEmpty: Bool { decks.isEmpty && folders.isEmpty }

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.homePath) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    header
                    top.padding(.horizontal, Theme.Spacing.gutter)
                    if !folders.isEmpty { folderList }
                    if !isEmpty {
                        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                            PageHeading(text: "Your boxes")
                            DeckShelves(decks: looseDecks, zoom: zoom, menu: menu) { newDeck(in: nil) }
                        }
                    }
                }
                .padding(.bottom, tabBarRoom)
            }
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .deck(let deck):
                    DeckDetailView(deck: deck).navigationTransition(.zoom(sourceID: deck.id, in: zoom))
                case .folder(let folder): FolderView(folder: folder, zoom: zoom)
                case .archive: ArchiveView()
                case .activity: ActivityView()
                }
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .create:
                    CreateMenuSheet(onNewDeck: { newDeck(in: nil) }, onNewFolder: newFolder, onImport: startImport)
                case .newDeck(let folder):
                    DeckFormSheet(deck: nil, folder: folder) { router.homePath.append(.deck($0)) }
                case .newFolder: FolderFormSheet(folder: nil)
                case .arrange: ArrangeSheet()
                case .edit(let deck): DeckFormSheet(deck: deck)
                case .move(let deck): MoveDeckSheet(deck: deck)
                case .addCards(let deck): AddCardsView(deck: deck)
                }
            }
            .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText],
                          onCompletion: importFile)
            .noticeAlert($notice)
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.xs) {
            StreakButton(streak: Streak(dates: reviews.map(\.date)).current()) { router.homePath.append(.activity) }
            Spacer()
            Menu {
                Button("Change the order", systemImage: "arrow.up.arrow.down") { sheet = .arrange }
                    .disabled(isEmpty)
                Button("Archive", systemImage: "archivebox") { router.homePath.append(.archive) }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .background(Theme.surface, in: .circle)
                    .contentShape(.circle)
            }
            .accessibilityLabel("Home options")
            IconButton(title: "Create", symbol: "plus") { sheet = .create }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, -Theme.Spacing.xs)
    }

    @ViewBuilder private var top: some View {
        if decks.isEmpty {
            WelcomeCard(onBrowse: { router.tab = .library }, onCreate: { newDeck(in: nil) })
        } else {
            let plan = TodayPlan(decks: decks, studied: studiedToday, goal: model.dailyGoal)
            TodayCard(plan: plan, hasMore: plan.cards.isEmpty && decks.contains { !$0.cardsForToday().isEmpty }) {
                let cards = plan.cards.isEmpty ? TodayPlan.cards(from: decks, newLimit: ProLimits.extraCards) : plan.cards
                router.study = StudyLaunch(cards: cards, scope: .today)
            }
        }
    }

    private var folderList: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            PageHeading(text: "Folders")
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(folders) { folder in
                    NavigationLink(value: HomeRoute.folder(folder)) { FolderPanel(folder: folder) }
                        .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
    }

    private var studiedToday: Int {
        Set(reviews.filter { Calendar.current.isDateInToday($0.date) }.map(\.cardID)).count
    }

    private var menu: DeckMenuActions {
        DeckMenuActions(onAddCards: { sheet = .addCards($0) }, onEdit: { sheet = .edit($0) }, onMove: { sheet = .move($0) },
                        onArchive: { pendingArchive = $0 }, onDelete: { pendingDelete = $0 })
    }

    private func newDeck(in folder: Folder?) {
        guard model.entitled || context.ownDeckCount() < ProLimits.freeDecks else {
            return router.askForPro(.decks) { sheet = .newDeck(folder) }
        }
        sheet = .newDeck(folder)
    }

    private func newFolder() {
        guard model.entitled || context.folderCount() < ProLimits.freeFolders else {
            return router.askForPro(.folders) { sheet = .newFolder }
        }
        sheet = .newFolder
    }

    private func startImport() {
        guard model.entitled || context.ownDeckCount() < ProLimits.freeDecks else {
            return router.askForPro(.decks) { importing = true }
        }
        importing = true
    }

    private func importFile(_ result: Result<URL, any Error>) {
        do {
            let url = try result.get()
            let rows = try CardImporter.rows(from: url)
            let deck = Deck(name: url.deletingPathExtension().lastPathComponent, coverID: DeckCover.standard.id,
                            sortIndex: context.nextDeckIndex())
            context.insert(deck)
            CardImporter.add(rows, to: deck)
            router.homePath.append(.deck(deck))
        } catch {
            notice = Notice(title: "Nothing imported",
                            message: "Use a CSV file with the front in the first column and the back in the second.")
        }
    }
}
