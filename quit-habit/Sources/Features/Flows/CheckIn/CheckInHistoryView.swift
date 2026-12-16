import Charts
import SwiftData
import SwiftUI

/// Premium: check-ins over a week, month or year, as emotion counts or confidence by day.
struct CheckInHistoryView: View {
    @Environment(Router.self) private var router
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @State private var range: HistoryRange = .week
    @State private var tab: HistoryTab = .emotions

    var body: some View {
        FlowPage(title: "My check-ins", accent: Theme.sunInk, buttonTint: Theme.sun, buttonForeground: Theme.onSun, leading: .close, onLeading: router.close, buttonTitle: nil) {
            Picker("Period", selection: $range) {
                ForEach(HistoryRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            Picker("Show", selection: $tab) {
                ForEach(HistoryTab.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            if inRange.isEmpty {
                ContentUnavailableView("No check-ins in this period", systemImage: "calendar",
                                       description: Text("Check in from the Progress tab to fill this chart."))
            } else {
                chart
                    .frame(height: Theme.Size.chart)
                    .card()
            }
        }
        .sensoryFeedback(.selection, trigger: range)
        .sensoryFeedback(.selection, trigger: tab)
    }

    private var inRange: [CheckIn] {
        let start = Calendar.current.date(byAdding: .day, value: -range.days, to: .now) ?? .now
        return checkIns.filter { $0.date >= start }
    }

    @ViewBuilder private var chart: some View {
        switch tab {
        case .emotions:
            Chart(CheckInEmotion.allCases) { emotion in
                BarMark(x: .value("Emotion", emotion.title),
                        y: .value("Days", inRange.filter { $0.emotionValue == emotion }.count))
                    .foregroundStyle(Theme.sun)
            }
        case .confidence:
            Chart(inRange.filter { $0.confidence != nil }) { checkIn in
                BarMark(x: .value("Day", checkIn.date, unit: .day),
                        y: .value("Confidence", checkIn.confidence ?? 0))
                    .foregroundStyle(Theme.accent)
            }
            .chartYScale(domain: 0...5)
        }
    }
}
