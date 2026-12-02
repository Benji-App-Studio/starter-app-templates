import SwiftData
import SwiftUI

/// The History tab: two weeks against the target, then every logged day of the last 90.
struct HistoryView: View {
    @Environment(AppModel.self) private var model
    @Query private var logs: [FoodLog]
    @State private var request: LogRequest?
    @State private var path: [DayRoute] = []

    static let chartDays = 14
    static let listDays = 90

    private let today: Int

    init() {
        let today = DayKey.today
        self.today = today
        let since = DayKey.shift(today, by: -(Self.listDays - 1))
        _logs = Query(filter: #Predicate<FoodLog> { $0.day >= since })
    }

    var body: some View {
        let days = DayTotal.group(logs)
        NavigationStack(path: $path) {
            List {
                DiaryHeader(title: "History")
                    .labelRow(top: Theme.Spacing.xs)

                if days.isEmpty {
                    ContentUnavailableView {
                        VStack(spacing: Theme.Spacing.md) {
                            PlateDrawing(size: Theme.Size.plateLarge)
                            Text("No days yet")
                                .font(Theme.Typeface.title)
                                .foregroundStyle(Theme.ink)
                        }
                    } description: {
                        Text("Every day you log shows up here, with its total against your target.")
                            .foregroundStyle(Theme.secondary)
                    } actions: {
                        Button(action: openLog) {
                            Text("Log food")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.onInk)
                                .padding(.horizontal, Theme.Spacing.lg)
                                .frame(minHeight: Theme.Size.primaryButton)
                                .background(Theme.ink, in: .rect(cornerRadius: Theme.Radius.control))
                        }
                        .buttonStyle(PressStyle())
                    }
                    .labelRow(top: Theme.Spacing.xl)
                } else {
                    TwoWeekPanel(days: chartDays(from: days), target: model.dailyTarget, today: today)
                        .labelRow(top: Theme.Spacing.lg)

                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Days")
                            .font(Theme.Typeface.section)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        LabelRule(weight: Theme.Rule.medium)
                    }
                    .labelRow(top: Theme.Spacing.xl)

                    ForEach(days) { total in
                        Button {
                            path.append(DayRoute(day: total.day))
                        } label: {
                            DayTotalRow(total: total, target: model.dailyTarget)
                        }
                        .buttonStyle(RowPressStyle())
                        .labelRow()
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .environment(\.defaultMinListRowHeight, 1)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DayRoute.self) { route in
                DayDetailView(day: route.day)
            }
            .sheet(item: $request) { request in
                LogFoodSheet(request: request)
            }
        }
    }

    private func chartDays(from days: [DayTotal]) -> [ChartDay] {
        let byDay = Dictionary(uniqueKeysWithValues: days.map { ($0.day, $0.totals.calories) })
        return (0..<Self.chartDays).map { index in
            let day = DayKey.shift(today, by: index - (Self.chartDays - 1))
            return ChartDay(day: day, calories: byDay[day] ?? 0)
        }
    }

    private func openLog() {
        request = LogRequest(day: today, meal: Meal.forTime())
    }
}
