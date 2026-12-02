import SwiftData
import SwiftUI

/// What the days add up to: the mood line over its five mood washes, the average and streak, the
/// mix of moods, and which tags travel with the good days and the hard ones. The page keeps this
/// shape from the first day; nothing is replaced by a placeholder.
struct TrendsView: View {
    @Binding var tab: AppTab

    @Query(sort: \CheckIn.day) private var checkIns: [CheckIn]
    @State private var range = TrendRange.month

    var body: some View {
        let today = DayKey.today
        let from = DayKey.adding(-(range.days - 1), to: today)
        let inRange = checkIns.filter { $0.day >= from && $0.day <= today }
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    PageHeader(overline: "\(inRange.count) of the last \(range.days) days written", title: "Trends")
                    RangeSwitch(selection: $range)
                }

                TrendsContent(checkIns: inRange, allDays: checkIns.map(\.day), range: range, today: today) { tab = .today }
                    .id(range)
                    .transition(.opacity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.page)
            .animation(Motion.step, value: range)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.paper)
        .sensoryFeedback(.selection, trigger: range)
    }
}
