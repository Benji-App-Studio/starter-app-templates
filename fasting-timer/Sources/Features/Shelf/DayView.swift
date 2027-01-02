import SwiftData
import SwiftUI

/// One day: its fasts and its water.
struct DayView: View {
    let number: Int
    let book: FastBook
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Environment(AppModel.self) private var model
    @Query private var waters: [DayLog]

    private var day: FastDay { book.day(number) }
    private var water: Int { waters.first { $0.day == number }?.waterMilliliters ?? 0 }

    var body: some View {
        SheetPage(title: number == clock.today ? "Today" : day.date.formatted(.dateTime.weekday(.wide).day().month(.wide))) {
            RowCard {
                if number == clock.today, let active = book.active {
                    row(active)
                    if !day.fasts.isEmpty { RowLine(inset: 40) }
                }
                ForEach(Array(day.fasts.enumerated()), id: \.element.persistentModelID) { index, fast in
                    if index > 0 { RowLine(inset: 40) }
                    row(fast)
                }
                if day.fasts.isEmpty, !(number == clock.today && book.active != nil) {
                    Text("No fast ended on this day.").font(Theme.Typeface.note).foregroundStyle(Theme.secondary).frame(minHeight: Theme.Size.row)
                }
            }
            if water > 0 {
                RowCard {
                    SettingRow(symbol: "drop.fill", title: "Water") { Text(Units.water(water, metric: model.profile.usesMetric)) }
                }
            }
        } foot: {
            MainButton(title: "Add a fast") { navigator.sheet = .edit(nil, day: number) }
        }
        .presentationDetents([.medium, .large])
    }

    private func row(_ fast: Fast) -> some View {
        Button { navigator.sheet = .edit(fast, day: number) } label: {
            SettingRow(symbol: fast.isRunning ? "flame.fill" : fast.isGoalReached(at: clock.now) ? "checkmark" : "circle.bottomhalf.filled",
                       title: fast.isRunning ? "Burning now" : FastFormat.duration(fast.duration(at: clock.now)),
                       note: fast.isRunning ? "Since \(FastFormat.moment(fast.startedAt, now: clock.now))"
                           : "\(FastFormat.time(fast.startedAt)) to \(FastFormat.time(fast.endedAt ?? .now)), \(fast.goalHours)-hour candle")
        }
        .buttonStyle(SinkStyle())
    }
}
