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
                if !searching {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(deck.name)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Button { showsAlgorithm = true } label: {
                            // One Text, so large type wraps it like a sentence instead of squeezing columns.
                            Text("\(Text("Learning algorithm:").foregroundStyle(Theme.ink)) \(Text(deck.algorithm.title).foregroundStyle(Theme.accent).fontWeight(.medium)) \(Text(Image(systemName: "info.circle")).foregroundStyle(Theme.muted))")
                                .font(Theme.Typeface.callout)
                                .multilineTextAlignment(.leading)
                                .frame(minHeight: Theme.Size.tap)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Learning algorithm: \(deck.algorithm.title)")
                        .accessibilityHint("Shows the algorithms")
                }

                DeckSummaryCard(deck: deck,
                                onStudy: { start(deck.cardsForToday()) },
                                onPractice: { start(deck.activeCards.sorted { ($0.due ?? .distantPast) < ($1.due ?? .distantPast) }) })
                }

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
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, isPresented: $searching, placement: .navigationBarDrawer, prompt: "Search cards")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Search cards", systemImage: "magnifyingglass") { searching = true }
                    .disabled(deck.cards.isEmpty)
                ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                Button("Deck settings", systemImage: "ellipsis") { showsSettings = true }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !searching {
                Button { showsAdd = true } label: {
                    Label("Add cards", systemImage: "plus")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onInverse)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tap + 4)
                        .background(Theme.inverse, in: .capsule)
                        .shadow(color: .black.opacity(0.16), radius: 10, y: 4)
                }
                .buttonStyle(PressStyle())
                // A floating control: past this size it would cover the content it floats over.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.bottom, Theme.Spacing.xs)
            }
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
            Text("Cards in deck (\(deck.cards.count))")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .accessibilityAddTraits(.isHeader)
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
            HStack(spacing: Theme.Spacing.xs) {
                chip(sort.title, symbol: "arrow.up.arrow.down", isActive: false) { showsSort = true }
                    .accessibilityLabel("Sort: \(sort.title)")
                Spacer(minLength: 0)
                chip("Filters", symbol: "line.3.horizontal.decrease", isActive: filter.isActive) { showsFilter = true }
                    .accessibilityValue(filter.isActive ? "On" : "Off")
            }
            .padding(.top, Theme.Spacing.xxs)
        }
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
