import SwiftUI

/// Every month small, newest year in view.
struct YearView: View {
    let diary: Diary
    let months: [Day]
    let onMonth: (Day) -> Void

    private var years: [(year: Int, months: [Day])] {
        Dictionary(grouping: months) { $0.parts.year }.map { ($0.key, $0.value) }.sorted { $0.0 < $1.0 }
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(years, id: \.year) { year, months in
                        Card(padding: Theme.Spacing.md) {
                            CardTitle(String(year))
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 18) {
                                ForEach(months, id: \.self) { month in
                                    Button { onMonth(month) } label: { SmallMonth(month: month, diary: diary) }
                                        .buttonStyle(SinkStyle())
                                        .id(month)
                                        .accessibilityLabel(month.monthName)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, 10)
                .padding(.bottom, Theme.Size.tabBar + 64)
            }
            .scrollIndicators(.hidden)
            .onAppear { reader.scrollTo(diary.today.monthStart, anchor: .center) }
        }
    }
}

/// Drawn in one go: twelve months of buttons would be slow.
private struct SmallMonth: View {
    let month: Day
    let diary: Diary

    var body: some View {
        let last = month + (month.daysInMonth - 1), info = diary.book.info(for: month...last), cells = Day.grid(month: month), isNow = diary.today.monthStart == month
        VStack(alignment: .leading, spacing: 5) {
            Text(month.text(.dateTime.month(.abbreviated))).font(Theme.Typeface.mark).foregroundStyle(isNow ? Theme.accentInk : Theme.ink)
            Canvas { context, size in
                let step = size.width / 7, dot = step * 0.78
                for (index, day) in cells.enumerated() {
                    guard let day, let one = info[day] else { continue }
                    let box = CGRect(x: CGFloat(index % 7) * step + (step - dot) / 2, y: CGFloat(index / 7) * step + (step - dot) / 2, width: dot, height: dot)
                    let color: Color = one.isBleeding ? Theme.rose : one.isExpectedPeriod ? Theme.roseSoft : one.phase == .bloom ? Theme.gold : one.phase == .fertile ? Theme.goldSoft : Theme.well
                    context.fill(Path(ellipseIn: box), with: .color(color))
                    if day == diary.today { context.stroke(Path(ellipseIn: box.insetBy(dx: -1, dy: -1)), with: .color(Theme.ink), lineWidth: 1.6) }
                }
            }
            .aspectRatio(7.0 / 6.0, contentMode: .fit)
        }
        .contentShape(.rect)
    }
}
