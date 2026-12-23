import SwiftData
import SwiftUI

/// The period's spending (or income) as a hatched donut with the total in the middle, then each
/// category with its share and amount.
struct InsightsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]
    @State private var offset = 0
    @State private var kind = CategoryKind.expense
    @State private var drawn = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var period: Period { model.period().shifted(by: offset, rules: model.rules) }

    var body: some View {
        let period = period
        let shares = InsightShare.make(entries: entries, period: period, kind: kind)
        let total = shares.reduce(0) { $0 + $1.amount }

        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    KindToggle(kind: $kind)
                    ZStack {
                        HatchedDonut(slices: shares.map { DonutSlice(id: $0.id, value: $0.amount, color: Theme.color($0.colorIndex)) }, progress: drawn)
                        VStack(spacing: Theme.Spacing.xxs) {
                            CaptionText(kind == .expense ? "Spent" : "Earned")
                            Text(model.money(total))
                                .font(Theme.Typeface.numeralMedium)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                                .contentTransition(.numericText(value: total))
                        }
                        .frame(maxWidth: Theme.Size.donut - 110)
                        .accessibilityElement(children: .combine)
                    }
                    .frame(width: Theme.Size.donut, height: Theme.Size.donut)

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ScriptTitle(kind == .expense ? "Expenses" : "Income")
                        if shares.isEmpty {
                            Text(kind == .expense ? "No spending in this period yet." : "No income in this period yet.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                                .dashedCard()
                        }
                        ForEach(shares) { share in
                            ShareRow(share: share, total: total)
                            if share.id != shares.last?.id { DashedRule() }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            // The bar rides on the scroll view so content fades softly beneath it, never cut mid-glyph.
            .safeAreaBar(edge: .top) {
                PeriodNavigator(title: period.title, isCurrent: offset == 0, step: { offset += $0 }, reset: { offset = 0 })
                    .frame(maxWidth: .infinity)
            }
        }
        .paperBackground()
        .animation(Motion.step, value: kind)
        .animation(Motion.step, value: offset)
        .sensoryFeedback(.selection, trigger: kind) { _, _ in model.haptics }
        .onAppear {
            // The donut draws itself in once; later visits and changes just crossfade.
            guard drawn == 0 else { return }
            withAnimation(reduceMotion ? nil : Motion.draw) { drawn = 1 }
        }
    }
}
