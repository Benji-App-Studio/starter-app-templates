import SwiftData
import SwiftUI

/// One envelope: what is in it, what went out, and how the periods before went.
struct EnvelopePage: View {
    let category: Category
    let offset: Int

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query(sort: Entry.newestFirst) private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @Query private var moves: [EnvelopeMove]
    @State private var movesMoney = false
    @State private var edits = false

    private func board(_ offset: Int) -> Board {
        Board(categories: categories, entries: entries, moves: moves, period: model.period(offset: offset),
              rules: model.rules, options: model.boardOptions)
    }

    var body: some View {
        let board = board(offset)
        ScrollView {
            if let envelope = board.envelopes.first(where: { $0.id == category.id }) {
                let own = entries.filter { $0.kind == .expense && $0.category?.id == category.id && board.period.contains($0.date) }
                VStack(spacing: Theme.Spacing.xl) {
                    VStack(spacing: Theme.Spacing.xs) {
                        EnvelopeCell(envelope: envelope)
                            .frame(maxWidth: 270)
                            .accessibilityRemoveTraits(.isButton)
                        Text(line(envelope))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    PrimaryButton(title: "New entry") { model.entrySheet = .new(.expense, category) }
                    HStack(spacing: Theme.Spacing.xs) {
                        if board.envelopes.count > 1 {
                            WashButton(title: "Move money", symbol: "arrow.left.arrow.right") { movesMoney = true }
                        }
                        WashButton(title: "Change", symbol: "pencil") { edits = true }
                    }
                    .padding(.top, -Theme.Spacing.sm)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        GroupTitle(own.isEmpty ? "Nothing went out yet" : "What went out")
                        if !own.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(own) { entry in
                                    EntryRow(entry: entry, showsDate: true) { model.entrySheet = .edit(entry) }
                                    if entry.id != own.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
                                }
                            }
                            .rowsCard()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    PeriodBars(title: "Spent before", values: bars, color: Theme.color(category.colorIndex), limit: envelope.limit)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            } else {
                // The envelope was taken apart while its page was open.
                Color.clear.frame(height: 1).onAppear { dismiss() }
            }
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .paperBackground()
        .toolbar { ToolbarItem(placement: .principal) { BarTitle(model.period(offset: offset).title(now: model.today)) } }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $movesMoney) { MoveSheet(from: category, offset: offset) }
        .sheet(isPresented: $edits) { CategoryEditor(category: category, kind: .expense) }
    }

    /// The last six periods up to the open one, oldest first.
    private var bars: [PeriodBar] {
        (0..<6).reversed().map { back in
            let period = model.period(offset: offset - back)
            let spent = entries.reduce(0.0) { sum, entry in
                entry.kind == .expense && entry.category?.id == category.id && period.contains(entry.date) ? sum + entry.amount : sum
            }
            return PeriodBar(period: period, amount: spent, isOpen: back == 0)
        }
    }

    private func line(_ envelope: Envelope) -> String {
        var parts = ["\(model.money(envelope.limit)) \(model.frequency.each)"]
        if abs(envelope.carried) > 0.004 { parts.append("\(model.money(envelope.carried, signed: true)) from before") }
        if abs(envelope.moved) > 0.004 { parts.append("\(model.money(envelope.moved, signed: true)) moved") }
        parts.append("\(model.money(envelope.spent)) spent")
        return parts.joined(separator: " · ")
    }
}
