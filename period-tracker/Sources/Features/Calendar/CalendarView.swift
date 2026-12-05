import SwiftData
import SwiftUI

/// Calendar, as the reference: Month and Year, logged and predicted periods, the fertile window and
/// ovulation, today and the chosen day. Below the month sit "Edit period" and a summary of the chosen
/// day that opens the day editor.
struct CalendarView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var mode: CalendarMode = .month
    @State private var month = DayKey.monthStart(.now)
    @State private var selected = DayKey.of(.now)
    @State private var showsEditPeriod = false

    var body: some View {
        let math = CycleMath(logs: logs, model: model)
        let byDay = Dictionary(logs.map { ($0.day, $0) }, uniquingKeysWith: { first, _ in first })
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Picker("View", selection: $mode) {
                        ForEach(CalendarMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch mode {
                    case .month:
                        VStack(spacing: Theme.Spacing.md) {
                            MonthHeader(month: $month)
                            CalendarMonthGrid(
                                month: month,
                                math: math,
                                logs: byDay,
                                showsFertility: model.showsFertilityLine,
                                selected: $selected
                            )
                            CalendarLegend(showsFertility: model.showsFertilityLine)
                        }
                        .card()
                        .gesture(swipe)
                        Button {
                            showsEditPeriod = true
                        } label: {
                            Label("Edit period dates", systemImage: "drop.fill")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.onAccent)
                                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                                .background(Theme.accent, in: .capsule)
                        }
                        .buttonStyle(PressStyle())
                        DaySummaryCard(
                            day: selected,
                            info: math.info(for: selected, loggedPeriod: byDay[selected]?.isPeriod ?? false),
                            log: byDay[selected],
                            showsFertility: model.showsFertilityLine,
                            onEdit: { model.openLog(selected) }
                        )
                    case .year:
                        YearGrid(math: math, logs: byDay, showsFertility: model.showsFertilityLine) { picked in
                            month = picked
                            mode = .month
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
                .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: mode)
            }
            .background(Theme.background)
            .navigationTitle("Calendar")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Today") {
                        month = DayKey.monthStart(.now)
                        selected = DayKey.of(.now)
                        mode = .month
                    }
                }
            }
            .sheet(isPresented: $showsEditPeriod) {
                EditPeriodSheet()
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.selection, trigger: month)
        .sensoryFeedback(.selection, trigger: mode)
    }

    /// Swipe left or right on the month to page.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30).onEnded { value in
            guard abs(value.translation.width) > abs(value.translation.height) else { return }
            let step = value.translation.width < 0 ? 1 : -1
            withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) {
                month = DayKey.addMonths(step, to: month)
            }
        }
    }
}
