import SwiftData
import SwiftUI

/// Averages over 1, 7 or 14 days for feeding, sleep and diapers, each against the period before.
struct TrendsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \LogEntry.start) private var all: [LogEntry]
    @State private var range: TrendRange = .week

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    private var entries: [LogEntry] {
        let id = profile.id
        return all.filter { $0.profileID == id }
    }

    private var metrics: [TrendMetric] {
        TrendMetric.allCases.filter { metric in metric.activities.contains { model.isOn($0) } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    SegmentedPicker(options: TrendRange.allCases.map { ($0, $0.title) }, selection: $range)
                    if profile.isParent {
                        EmptyNote(icon: "icon-tea", title: "Trends are for your baby",
                                  message: "Switch to your baby's profile on the Activity tab to see feeding, sleep and diaper trends.")
                            .cardSurface()
                    } else if entries.isEmpty {
                        EmptyNote(icon: "icon-trends", title: "Trends appear as you log",
                                  message: "After a day or two of feeds, sleep and diapers you'll see averages and how they change.")
                            .cardSurface()
                    } else {
                        ForEach(TrendMetric.Section.allCases, id: \.self) { section in
                            let list = metrics.filter { $0.section == section }
                            if !list.isEmpty {
                                SectionLabel(text: section.rawValue)
                                LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                                    ForEach(list) { metric in
                                        NavigationLink(value: metric) {
                                            MetricCard(metric: metric, range: range, entries: entries)
                                        }
                                        .buttonStyle(PressStyle())
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.step, value: range)
            }
            .background(Theme.background)
            .navigationTitle("Trends")
            .navigationDestination(for: TrendMetric.self) { metric in
                MetricDetailView(metric: metric, initialRange: range, entries: entries)
            }
        }
    }
}
