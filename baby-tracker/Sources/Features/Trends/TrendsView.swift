import SwiftData
import SwiftUI

/// What the days add up to for feeding, sleep and diapers, each against the days before.
struct TrendsView: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var entries: [LogEntry]

    init(profile: Profile) {
        self.profile = profile
        let id = profile.id
        _entries = Query(filter: #Predicate { $0.profileID == id }, sort: \.start)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                if profile.isParent {
                    EmptyNote(icon: "icon-tea", title: "Trends are for your baby",
                              message: "Switch to your baby at the top to see feeding, sleep and diapers over time.")
                } else if entries.isEmpty {
                    EmptyNote(icon: "icon-trends", title: "Trends appear as you log",
                              message: "After a day or two of feeds, sleep and diapers you see averages and how they change.")
                } else {
                    let book = TrendBook(entries: entries, today: model.today, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes)
                    ForEach(TrendMetric.Section.allCases, id: \.self) { section in
                        let metrics = TrendMetric.allCases.filter { $0.section == section && $0.activities.contains(where: model.isOn) }
                        if !metrics.isEmpty {
                            ListSection(title: section.rawValue) {
                                ForEach(metrics) { metric in
                                    Button { navigator.path.append(.metric(metric)) } label: {
                                        MetricRow(metric: metric, range: navigator.range, book: book)
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .animation(Motion.step, value: navigator.range)
        }
        .background(Theme.background)
    }
}
