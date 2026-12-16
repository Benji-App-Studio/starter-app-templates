import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Deck> { !$0.isArchived }, sort: \Deck.sortIndex) private var decks: [Deck]
    @Query(sort: \Folder.sortIndex) private var folders: [Folder]
    @Query private var reviews: [ReviewLog]
    @State private var sheet: HomeSheet?
    @State private var editMode: EditMode = .inactive
    @State private var pendingArchive: Deck?
    @State private var pendingDelete: Deck?
    @State private var importing = false
    @State private var notice: Notice?

    private var looseDecks: [Deck] { decks.filter { $0.folder == nil } }
    private var streak: Int { Streak(dates: reviews.map(\.date)).current() }
    private var isEmpty: Bool { decks.isEmpty && folders.isEmpty }

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.homePath) {
            List {
                if isEmpty {
                    Section {
                        HomeBanner(art: "art-bulb", title: "Unsure where to start?",
                                   message: "Add a ready-made deck from the library, or make your own cards.",
                                   actionTitle: "Browse library") { router.tab = .library }
                    }
                } else if !model.foldersTipDismissed {
                    Section {
                        HomeBanner(art: "art-stack", title: "Use folders to keep decks tidy",
                                   message: "Group decks by subject or by exam.",
                                   actionTitle: "Learn more", action: { sheet = .tour },
                                   onDismiss: { model.foldersTipDismissed = true })
                    }
                }

                if !folders.isEmpty {
                    Section {
                        ForEach(folders) { folder in
                            NavigationLink(value: HomeRoute.folder(folder)) { FolderRow(folder: folder) }
                        }
                        .onMove(perform: moveFolders)
                    } header: {
                        SectionLabel(text: "Folders")
                    }
                }

                if !looseDecks.isEmpty {
                    Section {
                        ForEach(looseDecks) { deck in
                            NavigationLink(value: HomeRoute.deck(deck)) { DeckRow(deck: deck) }
                                .deckRowActions(deck,
                                                onAddCards: { sheet = .addCards(deck) },
                                                onMove: { sheet = .move(deck) },
                                                onRename: { sheet = .rename(deck) },
                                                onArchive: { pendingArchive = deck },
                                                onDelete: { pendingDelete = deck })
                        }
                        .onMove(perform: moveDecks)
                    } header: {
                        SectionLabel(text: "Decks")
                    }
                }

                if !isEmpty {
                    Section {
                        createPrompt(font: Theme.Typeface.callout.weight(.medium))
                            .frame(minHeight: 64)
                    }
                    .listRowBackground(Color.clear)
                } else if typeSize.isAccessibilitySize {
                    // At large text sizes the banner reaches the middle of the screen, so the prompt follows it in the list.
                    Section {
                        createPrompt(font: Theme.Typeface.title)
                            .padding(.vertical, Theme.Spacing.md)
                    }
                    .listRowBackground(Color.clear)
                }

                Color.clear.frame(height: 72).listRowBackground(Color.clear)
            }
            .overlay {
                // An empty home puts the one thing to do in the middle of the screen.
                if isEmpty && !typeSize.isAccessibilitySize {
                    createPrompt(font: Theme.Typeface.title)
                        .padding(.horizontal, Theme.Spacing.section)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .environment(\.editMode, $editMode)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    StreakButton(streak: streak) { router.homePath.append(.activity) }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Archive", systemImage: "archivebox") { router.homePath.append(.archive) }
                    Button(editMode.isEditing ? "Done" : "Reorder", systemImage: editMode.isEditing ? "checkmark" : "pencil") {
                        withAnimation(Motion.step) { editMode = editMode.isEditing ? .inactive : .active }
                    }
                    .disabled(isEmpty)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                Button { sheet = .create(nil) } label: {
                    Label("Create", systemImage: "plus")
                        .labelStyle(.iconOnly)
                        .font(.title2.weight(.medium))
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: 56, height: 56)
                        .background(Theme.accent, in: .circle)
                        .overlay { Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1) }
                        .contentShape(.rect)
                }
                    .shadow(color: Theme.accent.opacity(0.3), radius: 10, y: 5)
                    .buttonStyle(PressStyle())
                    .padding(Theme.Spacing.gutter)
            }
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .deck(let deck): DeckDetailView(deck: deck)
                case .folder(let folder): FolderView(folder: folder)
                case .archive: ArchiveView()
                case .activity: ActivityView()
                }
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .create(let folder):
                    CreateMenuSheet(showsFolder: folder == nil,
                                    onNewDeck: { newDeck(in: folder) },
                                    onNewFolder: newFolder,
                                    onImport: { importing = true })
                case .newDeck(let folder):
                    DeckFormSheet(deck: nil, folder: folder) { router.homePath.append(.deck($0)) }
                case .newFolder: FolderFormSheet(folder: nil)
                case .rename(let deck): DeckFormSheet(deck: deck)
                case .move(let deck): MoveDeckSheet(deck: deck)
                case .addCards(let deck): AddCardsView(deck: deck)
                case .tour: FolderTourView()
                }
            }
            .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .tabSeparatedText, .plainText]) { result in
                importFile(result)
            }
            .noticeAlert($notice)
            .haptic(.impact(weight: .light), trigger: editMode.isEditing)
        }
    }

    /// "Create new deck, or add one from the Library", with the key words in ink and the rest quieter.
    private func createPrompt(font: Font) -> some View {
        Button {
            sheet = .create(nil)
        } label: {
            VStack(spacing: 2) {
                Text("\(Text("\(Image(systemName: "plus.circle")) Create new").foregroundStyle(Theme.ink)) \(Text("deck").foregroundStyle(Theme.muted))")
                Text("\(Text("or add one from the").foregroundStyle(Theme.muted)) \(Text("\(Image(systemName: "books.vertical")) Library").foregroundStyle(Theme.ink))")
            }
            .font(font)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Create new deck, or add one from the Library")
    }

    private func newDeck(in folder: Folder?) {
        guard model.entitled || context.liveDeckCount() < ProLimits.freeDecks else {
            router.showsPaywall = true
            return
        }
        sheet = .newDeck(folder)
    }

    private func newFolder() {
        guard model.entitled || context.folderCount() < ProLimits.freeFolders else {
            router.showsPaywall = true
            return
        }
        sheet = .newFolder
    }

    private func moveDecks(from source: IndexSet, to destination: Int) {
        var ordered = looseDecks
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, deck) in ordered.enumerated() { deck.sortIndex = index }
    }

    private func moveFolders(from source: IndexSet, to destination: Int) {
        var ordered = folders
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, folder) in ordered.enumerated() { folder.sortIndex = index }
    }

    private func importFile(_ result: Result<URL, any Error>) {
        guard model.entitled || context.liveDeckCount() < ProLimits.freeDecks else {
            router.showsPaywall = true
            return
        }
        do {
            let url = try result.get()
            let rows = try CardImporter.rows(from: url)
            let deck = Deck(name: url.deletingPathExtension().lastPathComponent, emoji: "📥", sortIndex: context.nextDeckIndex())
            context.insert(deck)
            CardImporter.add(rows, to: deck)
            router.homePath.append(.deck(deck))
        } catch {
            notice = Notice(title: "Nothing imported",
                            message: "Use a CSV file with the front in the first column and the back in the second.")
        }
    }
}
