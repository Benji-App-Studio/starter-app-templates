import SwiftData
import SwiftUI

/// Premium: check-ins over a week, month or year, as emotions or as confidence over time.
struct CheckInHistoryView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                                       description: Text("Check in from the Progress tab to fill this page."))
            } else {
                Text(summary)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                switch tab {
                case .emotions:
                    EmotionHistory(checkIns: inRange)
                case .confidence where inRange.contains { $0.confidence != nil }:
                    ConfidenceHistory(checkIns: inRange, range: range)
                case .confidence:
                    Text("You chose not to say how confident you were in this period.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .card()
                }
            }
        }
        .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: range)
        .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: tab)
        .sensoryFeedback(.selection, trigger: range)
        .sensoryFeedback(.selection, trigger: tab)
    }

    private var inRange: [CheckIn] {
        let dates = range.dates()
        return checkIns.filter { dates.contains($0.date) }
    }

    /// "7 check-ins in the last 30 days, most often calm."
    private var summary: String {
        let count = inRange.count == 1 ? "1 check-in" : "\(inRange.count) check-ins"
        let counts = Dictionary(grouping: inRange.compactMap(\.emotionValue)) { $0 }.mapValues(\.count)
        let most = counts.filter { $0.value == counts.values.max() }
        guard inRange.count > 1, most.count == 1, let emotion = most.keys.first else { return "\(count) \(range.phrase)." }
        return "\(count) \(range.phrase), most often \(emotion.title.lowercased())."
    }
}
