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
                VStack(alignment: .leading, spacing: 0) {
                    TabProfileHeader(profile: profile, babies: babies) {
                        if !profile.isParent { RangeButtons(range: $range) }
                    }
                    if profile.isParent {
                        EmptyNote(icon: "icon-tea", title: "Trends are for your baby",
                                  message: "Switch to your baby's profile to see feeding, sleep and diaper trends.")
                    } else if entries.isEmpty {
                        EmptyNote(icon: "icon-trends", title: "Trends appear as you log",
                                  message: "After a day or two of feeds, sleep and diapers you'll see averages and how they change.")
                    } else {
                        ForEach(TrendMetric.Section.allCases, id: \.self) { section in
                            let list = metrics.filter { $0.section == section }
                            if !list.isEmpty {
                                Text(section.rawValue)
                                    .font(Theme.Typeface.display)
                                    .foregroundStyle(Theme.ink)
                                    .accessibilityAddTraits(.isHeader)
                                    .padding(.horizontal, Theme.Spacing.gutter)
                                    .padding(.top, Theme.Spacing.lg)
                                    .padding(.bottom, Theme.Spacing.sm)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
                                ForEach(list) { metric in
                                    NavigationLink(value: metric) {
                                        MetricRow(metric: metric, range: range, entries: entries)
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.step, value: range)
                .animation(Motion.step, value: profile.id)
            }
            .background(Theme.background)
            .statusBarFill()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: TrendMetric.self) { metric in
                MetricDetailView(metric: metric, initialRange: range, entries: entries, profileName: profileName)
            }
        }
    }

    private var profileName: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: model.parentName
        }
    }
}
