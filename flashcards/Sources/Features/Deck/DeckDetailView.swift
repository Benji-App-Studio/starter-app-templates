import SwiftData
import SwiftUI

struct DeckDetailView: View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.pageSize) private var page
    @Environment(AppModel.self) private var model
    @Bindable var deck: Deck
    @State private var query = ""
    @State private var searching = false
    @State private var sort: CardSort = .nextReview
    @State private var filter = CardFilter()
    @State private var showsAlgorithm = false
    @State private var showsSort = false
    @State private var showsFilter = false
    @State private var showsSettings = false
    @State private var showsAdd = false
    @State private var editing: Card?
    @State private var moving: Card?
    /// Deleted from the edit sheet; it goes once that sheet has closed.
    @State private var doomed: Card?
    @State private var pendingDelete: Card?
    @State private var confirmsCardDelete = false

    private var visibleCards: [Card] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        let matching = deck.cards.filter { card in
            filter.includes(card, algorithm: deck.algorithm)
                && (needle.isEmpty || card.front.localizedStandardContains(needle) || card.back.localizedStandardContains(needle))
        }
        return sort.sorted(matching)
    }

    private var counts: [LearningStatus: Int] {
        Dictionary(uniqueKeysWithValues: LearningStatus.allCases.map { ($0, deck.count($0)) })
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if !searching {
                    DeckHeader(deck: deck, onStudy: { start(StudyScope.deck(deck).nextCards(in: context, goal: model.dailyGoal)) },
                               onPractice: { start(deck.activeCards.sorted { ($0.due ?? .distantPast) < ($1.due ?? .distantPast) }) },
                               onAdd: { showsAdd = true })
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if deck.cards.isEmpty {
                        EmptyStateView(art: "art-stack", title: "No cards yet",
                                       message: "Add cards one by one, or import a CSV file from deck settings.")
                    } else {
                        cardsHeader
                        cardList
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.section)
                .frame(maxWidth: .infinity, minHeight: page.height * 0.6, alignment: .top)
                .background(Theme.background, in: .rect(topLeadingRadius: Theme.Radius.tray, topTrailingRadius: Theme.Radius.tray))
            }
            .background(deck.cover.table)
        }
        .background {
            // The table shows above the page when it is pulled down, the page's own ground below it.
            VStack(spacing: 0) {
                deck.cover.table
                Theme.background
            }
            .ignoresSafeArea()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, isPresented: $searching, placement: .navigationBarDrawer, prompt: "Search cards")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Search cards", systemImage: "magnifyingglass") { searching = true }
                    .disabled(deck.cards.isEmpty)
                Button("Add cards", systemImage: "plus") { showsAdd = true }
                Button("Deck settings", systemImage: "ellipsis") { showsSettings = true }
            }
        }
        .sheet(isPresented: $showsAlgorithm) { AlgorithmSheet(deck: deck) }
        .sheet(isPresented: $showsSort) { SortSheet(sort: $sort) }
        .sheet(isPresented: $showsFilter) { FilterSheet(filter: $filter, algorithm: deck.algorithm) }
        .sheet(isPresented: $showsAdd) { AddCardsView(deck: deck) }
        .sheet(isPresented: $showsSettings) { DeckSettingsView(deck: deck, onArchive: archiveDeck, onDelete: deleteDeck) }
        .sheet(item: $editing, onDismiss: deletePending) { card in EditCardView(card: card) { doomed = card } }
        .sheet(item: $moving) { MoveCardSheet(card: $0) }
        .confirmationDialog("Delete this card?", isPresented: $confirmsCardDelete, titleVisibility: .visible, presenting: pendingDelete) { card in
            Button("Delete", role: .destructive) {
                withAnimation(Motion.step) { context.delete(card) }
                pendingDelete = nil
            }
        } message: { _ in
            Text("The card and its schedule go. You cannot get them back.")
        }
    }

    private var cardList: some View {
        LazyVStack(spacing: Theme.Spacing.xs) {
            ForEach(visibleCards) { card in
                CardRow(card: card, algorithm: deck.algorithm,
                        onEdit: { editing = card },
                        onMove: { moving = card },
                        onDelete: { pendingDelete = card; confirmsCardDelete = true })
            }
            if visibleCards.isEmpty {
                Text("No cards match. Try another search or reset the filter.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.lg)
            }
        }
        .animation(Motion.step, value: sort)
        .animation(Motion.step, value: filter)
    }

    private var cardsHeader: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(deck.cards.count == 1 ? "1 card" : "\(deck.cards.count) cards")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .accessibilityAddTraits(.isHeader)
            StatusBar(counts: counts)
            StatusLegend(counts: counts, algorithm: deck.algorithm)
            Button { showsAlgorithm = true } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: deck.algorithm.symbol)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Learning algorithm")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Text(deck.algorithm.title)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: 56)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .contentShape(.rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Shows the algorithms")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    sortChip
                    Spacer(minLength: 0)
                    filterChip
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    sortChip
                    filterChip
                }
            }
            .padding(.top, Theme.Spacing.xxs)
        }
    }

    private var sortChip: some View {
        chip(sort.title, symbol: "arrow.up.arrow.down", isActive: false) { showsSort = true }
            .accessibilityLabel("Sort: \(sort.title)")
    }

    private var filterChip: some View {
        chip("Filters", symbol: "line.3.horizontal.decrease", isActive: filter.isActive) { showsFilter = true }
            .accessibilityValue(filter.isActive ? "On" : "Off")
    }

    /// A grey capsule with an icon, for sort and filter. Accent when it is narrowing the list.
    private func chip(_ title: String, symbol: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(isActive ? Theme.onAccent : Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: 34)
                .background(isActive ? Theme.accent : Theme.field, in: .capsule)
                .frame(minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private func start(_ cards: [Card]) {
        guard !cards.isEmpty else { return }
        router.study = StudyLaunch(cards: cards, scope: .deck(deck))
    }

    private func deletePending() {
        guard let card = doomed else { return }
        doomed = nil
        withAnimation(Motion.step) { context.delete(card) }
    }

    private func archiveDeck() {
        leave()
        deck.isArchived = true
    }

    /// The deck goes once its page has slid away, so nothing on screen reads a deleted deck.
    private func deleteDeck() {
        leave()
        let doomed = deck
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            context.delete(doomed)
        }
    }

    private func leave() {
        showsSettings = false
        if !router.homePath.isEmpty { router.homePath.removeLast() }
    }
}
