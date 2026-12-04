import SwiftUI

/// "My progress": the smoke-free timer (or the quit-day card) and the three figures.
struct ProgressSection: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    let math: QuitMath

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "My progress")
            if math.hasQuit {
                NavigationLink(value: DashboardRoute.metric(.smokeFree)) {
                    SmokeFreeCard(elapsed: math.elapsed)
                }
                .buttonStyle(PressStyle())
            } else {
                QuitDayCard(timeUntilQuit: math.timeUntilQuit)
            }
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                tile(.money, value: Currency.format(math.moneySaved, code: model.profile.currencyCode))
                tile(.units, value: math.unitsAvoided.formatted(.number.precision(.fractionLength(0))))
                tile(.time, value: Goal.duration(days: math.minutesSaved / 1_440))
            }
            if !math.hasQuit {
                Text("These start counting on your quit day.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    private func tile(_ metric: Metric, value: String) -> some View {
        NavigationLink(value: DashboardRoute.metric(metric)) {
            MetricTile(metric: metric, value: value)
        }
        .buttonStyle(PressStyle())
    }
}
