import SwiftData
import SwiftUI

/// Mine: statistics. My cycles with a link to the full report, symptoms of the last month, water,
/// weight and workouts, the next dates, and Pro. Settings sits behind the gear.
struct MineView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \DayLog.day) private var logs: [DayLog]

    var body: some View {
        let math = CycleMath(logs: logs, model: model)
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    NavigationLink {
                        CycleReportView()
                    } label: {
                        CyclesCard(math: math)
                    }
                    .buttonStyle(PressStyle())
                    if model.showsFertilityLine, math.hasData {
                        NextDatesCard(math: math)
                    }
                    SymptomStatsCard(logs: logs)
                    BodyStatsCard(logs: logs)
                    if !model.isPro {
                        ProCard { model.presentPaywall(.plans) }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Theme.background)
            .navigationTitle("Mine")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        model.showsSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
        }
    }
}
