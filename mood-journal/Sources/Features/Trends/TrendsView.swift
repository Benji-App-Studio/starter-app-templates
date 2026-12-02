import SwiftData
import SwiftUI

/// What the days add up to: the mood line, the average and streak, the mix of moods, and which
/// tags travel with the good days and the hard ones.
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
                PageHeader(overline: inRange.count >= 2 ? "\(inRange.count) of the last \(range.days) days" : nil, title: "Trends")
                Picker("Range", selection: $range) {
                    ForEach(TrendRange.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)

                Group {
                    if inRange.count < 2 {
                        TrendsEmptyState(range: range) { tab = .today }
                    } else {
                        TrendsContent(checkIns: inRange, allDays: checkIns.map(\.day), range: range, today: today)
                    }
                }
                .id(range)
                .transition(.opacity)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.page)
            .animation(Motion.step, value: range)
        }
        .background(Theme.paper)
        .sensoryFeedback(.selection, trigger: range)
    }
}
