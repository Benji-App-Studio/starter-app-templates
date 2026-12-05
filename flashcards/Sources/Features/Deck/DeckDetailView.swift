import SwiftData
import SwiftUI

struct DeckDetailView: View {
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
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
    @State private var launch: StudyLaunch?
    @State private var editing: Card?
    @State private var moving: Card?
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
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Button { showsAlgorithm = true } label: {
                    // One Text, so large type wraps it like a sentence instead of squeezing columns.
                    Text("\(Text("Learning algorithm:").foregroundStyle(Theme.secondary)) \(Text(deck.algorithm.title).foregroundStyle(Theme.ink).fontWeight(.semibold)) \(Text(Image(systemName: "info.circle")).foregroundStyle(Theme.accent))")
                        .font(Theme.Typeface.callout)
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: Theme.Size.tap)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Learning algorithm: \(deck.algorithm.title)")

                DeckSummaryCard(deck: deck,
                                onStudy: { start(deck.cardsForToday()) },
                                onPractice: { start(deck.activeCards.sorted { ($0.due ?? .distantPast) < ($1.due ?? .distantPast) }) })

                if !deck.cards.isEmpty {
                    cardsHeader
                    LazyVStack(spacing: Theme.Spacing.xs) {
                        ForEach(visibleCards) { card in
                            CardRow(card: card, algorithm: deck.algorithm,
                                    onEdit: { editing = card },
                                    onMove: { moving = card },
                                    onDelete: { pendingDelete = card; confirmsCardDelete = true })
                        }
                    }
                    if visibleCards.isEmpty {
                        Text("No cards match. Try another search or reset the filter.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Theme.Spacing.lg)
                    }
                } else {
                    EmptyStateView(art: "art-stack", title: "No cards yet",
                                   message: "Add cards one by one, or import a CSV file from deck settings.")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, 96)
        }
        .background(Theme.background)
        .navigationTitle(deck.name)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, isPresented: $searching, placement: .navigationBarDrawer, prompt: "Search cards")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                Button("Deck settings", systemImage: "ellipsis") { showsSettings = true }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button { showsAdd = true } label: {
                Label("Add cards", systemImage: "plus")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onInverse)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: 52)
                    .background(Theme.inverse, in: .capsule)
                    .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
            }
            .buttonStyle(PressStyle())
            .padding(.bottom, Theme.Spacing.xs)
        }
        .sheet(isPresented: $showsAlgorithm) { AlgorithmSheet(deck: deck) }
        .sheet(isPresented: $showsSort) { SortSheet(sort: $sort) }
        .sheet(isPresented: $showsFilter) { FilterSheet(filter: $filter, algorithm: deck.algorithm) }
        .sheet(isPresented: $showsAdd) { AddCardsView(deck: deck) }
        .sheet(isPresented: $showsSettings) { DeckSettingsView(deck: deck, onDelete: deleteDeck) }
        .sheet(item: $editing) { EditCardView(card: $0, deck: deck) }
        .sheet(item: $moving) { MoveCardSheet(card: $0, from: deck) }
        .fullScreenCover(item: $launch) { StudyView(deck: $0.deck, cards: $0.cards) }
        .confirmationDialog("Delete this card?", isPresented: $confirmsCardDelete, titleVisibility: .visible, presenting: pendingDelete) { card in
            Button("Delete", role: .destructive) {
                withAnimation(Motion.step) { context.delete(card) }
                pendingDelete = nil
            }
        } message: { _ in
            Text("Its review history goes with it. This action is irreversible.")
        }
    }

    private var cardsHeader: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text("Cards in deck (\(deck.cards.count))")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Spacer()
                Button { searching = true } label: {
                    Label("Search", systemImage: "magnifyingglass")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                Button { showsSort = true } label: {
                    Label("Sort", systemImage: "arrow.up.arrow.down")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                Button {
                    showsFilter = true
                } label: {
                    Label("Filter", systemImage: filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
            .foregroundStyle(Theme.accent)
            StatusBar(counts: counts)
            HStack(spacing: Theme.Spacing.md) {
                ForEach(LearningStatus.allCases) { status in
                    HStack(spacing: Theme.Spacing.xxs) {
                        Circle().fill(status.color).frame(width: 8, height: 8)
                        Text("\(status.title(for: deck.algorithm)) \(counts[status] ?? 0)")
                    }
                }
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .accessibilityElement(children: .combine)
        }
    }

    private func start(_ cards: [Card]) {
        guard !cards.isEmpty else { return }
        launch = StudyLaunch(deck: deck, cards: deck.shuffle ? cards.shuffled() : cards)
    }

    private func deleteDeck() {
        showsSettings = false
        if !router.homePath.isEmpty { router.homePath.removeLast() }
        let doomed = deck
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            context.delete(doomed)
        }
    }
}
