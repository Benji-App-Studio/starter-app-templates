import SwiftData
import SwiftUI

/// Mark the days of your periods. Nothing changes until you save.
struct DatesView: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var days: Set<Day>

    init(diary: Diary) {
        self.diary = diary
        _days = State(initialValue: Set(diary.logs.values.filter { $0.isPeriod && $0.date <= diary.today }.map(\.date)))
    }

    var body: some View {
        SheetPage(title: "Your periods", note: "Tap the first day, and the usual length is marked. Tap a day again to take it away.") {
            PeriodMonths(days: $days, today: diary.today, length: diary.book.averagePeriod, count: 12)
        } foot: {
            MainButton(title: "Save") {
                PeriodKeeper.follow(days, diary, model: model, in: context)
                dismiss()
            }
        }
    }
}

/// Months to tap in, the newest first. Also on the first start.
struct PeriodMonths: View {
    @Binding var days: Set<Day>
    let today: Day
    let length: Int
    let count: Int

    var body: some View {
        LazyVStack(spacing: Theme.Spacing.md) {
            ForEach(0..<count, id: \.self) { back in
                let month = today.monthStart.addingMonths(-back)
                Card(padding: Theme.Spacing.sm, spacing: Theme.Spacing.xs) {
                    CardTitle(month.monthName).padding(.leading, Theme.Spacing.xs).padding(.top, Theme.Spacing.xxs)
                    MonthGrid(month: month, info: info(month), today: today, opensAhead: false) { day in
                        withAnimation(Motion.quick) { days = PeriodSelection.tap(day, in: days, length: length, today: today) }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: days)
    }

    private func info(_ month: Day) -> [Day: CycleBook.Info] {
        var result: [Day: CycleBook.Info] = [:]
        for offset in 0..<month.daysInMonth where days.contains(month + offset) { result[month + offset] = .init(phase: .period, isBleeding: true) }
        return result
    }
}
