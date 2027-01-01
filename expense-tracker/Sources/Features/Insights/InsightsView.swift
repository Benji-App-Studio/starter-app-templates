import SwiftData
import SwiftUI

/// Where the money went: one banknote, cut up between the categories, the list that belongs to it,
/// and the last six periods.
struct InsightsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var entries: [Entry]
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var offset = 0
    @State private var kind = CategoryKind.expense
    @State private var picked: UUID?

    var body: some View {
        let period = model.period(offset: offset)
        let rows = rows(in: period)
        let before = Dictionary(uniqueKeysWithValues: self.rows(in: model.period(offset: offset - 1)).map { ($0.id, $0.amount) })
        let total = rows.reduce(0) { $0 + $1.amount }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                PeriodHeader(offset: $offset) { EmptyView() }
                KindSwitch(options: CategoryKind.allCases, selection: $kind) { $0 == .expense ? "Money out" : "Money in" }
                    .padding(.top, -Theme.Spacing.xs)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    VStack(alignment: .leading, spacing: -4) {
                        Text(kind == .expense ? "Spent" : "Earned")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        RollingMoney(value: total)
                            .font(Theme.Typeface.hero)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(change(total, before.values.reduce(0, +)))
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, 6)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .accessibilityElement(children: .combine)
                    CutNote(rows: rows, picked: picked)
                        .id("\(offset)-\(kind.rawValue)")
                        .transition(reduceMotion ? .opacity : .asymmetric(insertion: .opacity, removal: .opacity))
                }
                if !rows.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(rows) { row in
                            Button { pick(row.id) } label: { share(row, of: total, before: before[row.id] ?? 0) }
                                .buttonStyle(PressStyle())
                            if row.id != rows.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
                        }
                    }
                    .rowsCard()
                }
                PeriodBars(title: "The last six", values: bars, color: kind == .expense ? Theme.accent : Theme.positive) { bar in
                    guard let index = bars.firstIndex(where: { $0.id == bar.id }) else { return }
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { offset = index - 5 }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.tabClearance)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true, for: .top)
        .clockGround()
        .paperBackground()
        .onChange(of: kind) { picked = nil }
        .onChange(of: offset) { picked = nil }
        .onChange(of: model.frequency) { offset = 0 }
        .onChange(of: model.dataGeneration) { offset = 0 }
        .sensoryFeedback(.selection, trigger: picked) { _, _ in model.haptics }
    }

    private func rows(in period: Period) -> [CategoryTotal] {
        let sums = Sums(entries: entries, period: period)
        return CategoryTotal.rows(kind == .expense ? sums.spent : sums.earned, categories.filter { $0.kind == kind },
                                  without: kind == .expense ? sums.spentWithoutCategory : sums.earnedWithoutCategory)
    }

    /// Always the six periods up to the open one; the one on the page is the dark one.
    private var bars: [PeriodBar] {
        (0..<6).map { index in
            let period = model.period(offset: index - 5)
            let sums = Sums(entries: entries, period: period)
            return PeriodBar(period: period, amount: kind == .expense ? sums.allSpent : sums.allEarned, isOpen: index - 5 == offset)
        }
    }

    private func pick(_ id: UUID) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { picked = picked == id ? nil : id }
    }

    private func share(_ row: CategoryTotal, of total: Double, before: Double) -> some View {
        MoneyRow(symbol: row.symbol, colorIndex: row.colorIndex, amount: model.money(row.amount)) {
            Text(row.name)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
            Text(picked == row.id ? change(row.amount, before) : (total > 0 ? row.amount / total : 0).formatted(.percent.precision(.fractionLength(0))))
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.secondary)
                .lineLimit(nil)
                .contentTransition(.opacity)
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .frame(minHeight: 60)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(picked == row.id ? .isSelected : [])
        .accessibilityHint("Shows the change since \(model.frequency.lastOne)")
    }

    private func change(_ now: Double, _ before: Double) -> String {
        let last = offset == 0 ? model.frequency.lastOne : "the one before"
        if now == 0, before == 0 { return kind == .expense ? "Nothing went out." : "Nothing came in." }
        if before == 0 { return "Nothing in \(last)" }
        let difference = now - before
        if abs(difference) < 0.005 { return "The same as \(last)" }
        return "\(model.money(abs(difference))) \(difference > 0 ? "more" : "less") than \(last)"
    }
}
