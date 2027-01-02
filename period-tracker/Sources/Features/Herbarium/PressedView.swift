import SwiftUI

/// One pressed flower, large, and what was written on its days.
struct PressedView: View {
    let diary: Diary
    let cycle: CycleBook.Cycle
    @Environment(Navigator.self) private var navigator

    private var end: Day { cycle.end ?? diary.today }
    private var written: [DayLog] { diary.logs.values.filter { $0.date >= cycle.start && $0.date <= end && $0.hasDetails }.sorted { $0.day < $1.day } }

    var body: some View {
        SheetPage(title: cycle.start.monthName, note: Day.span(cycle.start...end)) {
            PressedFlower(petals: diary.petals(of: cycle), tilt: FlowerDrawing.noise(cycle.start.number) * 24 - 12)
                .frame(maxWidth: 300)
                .padding(.vertical, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background { Paper() }
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
            RowCard {
                FactRow(title: "Length", value: (cycle.length ?? 0).days)
                RowLine()
                FactRow(title: "Period", value: cycle.periodLength.days)
                let symptoms = diary.symptoms(in: cycle).prefix(3)
                if !symptoms.isEmpty {
                    RowLine()
                    FactRow(title: "Most often", value: symptoms.map(\.symptom.title).joined(separator: ", "))
                }
            }
            if !written.isEmpty {
                RowCard(title: "What you wrote") {
                    ForEach(Array(written.enumerated()), id: \.element.day) { index, log in
                        if index > 0 { RowLine() }
                        Button { navigator.afterSheet { $0.sheet = .day(log.date) } } label: {
                            FactRow(title: log.date.short, value: CycleWords.summary(log), isStrong: false)
                        }
                        .buttonStyle(SinkStyle())
                    }
                }
            }
        }
    }
}
