import SwiftData
import SwiftUI

/// What is left to spend, the envelopes, and below them the money that went out or came in without one.
struct HomeView: View {
    @Binding var path: [Route]

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @Query private var moves: [EnvelopeMove]
    @Namespace private var namespace
    @State private var offset = 0
    @State private var fills = false
    @State private var showsSettings = false
    @State private var moveFrom: Category?

    var body: some View {
        let board = Board(categories: categories, entries: entries, moves: moves, period: model.period(offset: offset),
                          rules: model.rules, options: model.boardOptions)
        NavigationStack(path: $path) {
            ScrollViewReader { scroller in
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        PeriodHeader(offset: $offset) {
                            IconButton(symbol: "gearshape", label: "Settings") { showsSettings = true }
                        }
                        if board.total + board.carried != 0 {
                            LeftToSpend(board: board, isCurrent: offset == 0)
                        } else {
                            FirstEnvelopesCard(hasEnvelopes: !board.envelopes.isEmpty) { fills = true }
                        }
                        if !board.envelopes.isEmpty {
                            EnvelopeGrid(board: board, offset: offset, namespace: namespace,
                                         open: { path.append(.envelope($0, offset: offset)) }, move: { moveFrom = $0 })
                            if board.period.contains(model.today), !model.autoBudget, board.unassigned > 0.005 {
                                UnassignedCard(amount: board.unassigned) { fills = true }
                            }
                            WashButton(title: "Change the envelopes", symbol: "slider.horizontal.3") { fills = true }
                        }
                        if !board.loose.isEmpty {
                            TotalsCard(title: board.envelopes.isEmpty ? "Spent" : "Spent without an envelope", rows: board.loose)
                        }
                        if !board.earned.isEmpty {
                            TotalsCard(title: "Money in", rows: board.earned, isIncome: true)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .safeAreaPadding(.bottom, Theme.Size.tabClearance)
                .scrollIndicators(.hidden)
                .scrollEdgeEffectHidden(true, for: .top)
                .onChange(of: model.flight) { _, flight in
                    guard let flight else { return }
                    Task {
                        // With the keyboard still up the page would count as half as high. And only as far
                        // as needed: an envelope that is on the screen stays where it is.
                        try? await Task.sleep(for: Motion.editorCloses)
                        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { if path.isEmpty { scroller.scrollTo(flight.categoryID) } }
                    }
                }
            }
            .clockGround()
            .paperBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: namespace)
        }
        .onChange(of: model.dataGeneration) { offset = 0 }
        .sheet(isPresented: $fills) { FillSheet() }
        .sheet(isPresented: $showsSettings) { SettingsView() }
        .sheet(item: $moveFrom) { MoveSheet(from: $0, offset: offset) }
    }
}
