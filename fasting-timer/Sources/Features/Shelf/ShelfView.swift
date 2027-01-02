import SwiftData
import SwiftUI

/// Every day is a candle, as tall as the hours that were fasted. It is lit when it burned to the end.
struct ShelfView: View {
    let book: FastBook
    @Environment(FastLog.self) private var log
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @State private var weeksShown = 6

    /// Weeks as day numbers, newest first, each from the first weekday of this calendar.
    private var weeks: [[Int]] {
        let weekday = Calendar.current.component(.weekday, from: FastCalendar.date(ofDay: clock.today))
        let start = clock.today - (weekday - Calendar.current.firstWeekday + 7) % 7
        let count = max(1, (start + 6 - min(book.firstDay ?? clock.today, clock.today)) / 7 + 1)
        return (0..<min(count, weeksShown)).map { week in (0..<7).map { start - week * 7 + $0 } }
    }
    private var hasMore: Bool { (book.firstDay ?? clock.today) < (weeks.last?.first ?? 0) }

    var body: some View {
        Page(title: "Shelf") {
            FactRow(facts: [
                ("\(book.streak)", book.streak == 1 ? "day in a row" : "days in a row"),
                (book.longest.map { FastFormat.hours($0.duration(at: .now)) } ?? "–", "longest fast"),
                (book.average(today: clock.today).map(FastFormat.hours) ?? "–", "average of 30 days"),
            ])
            if book.finished.isEmpty {
                Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.xs) {
                    CardTitle("Your first candle goes here")
                    Text("When a fast ends, its candle comes on the shelf. You can also add one from before.")
                        .font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                }
            }
            LazyVStack(spacing: Theme.Spacing.md) {
                ForEach(Array(weeks.enumerated()), id: \.element.first) { index, days in
                    WeekShelf(days: days.map(book.day), today: clock.today, active: book.active, title: title(index, days)) { navigator.sheet = .day($0) }
                }
            }
            if hasMore {
                QuietButton(title: "Older weeks") { withAnimation(Motion.arrive) { weeksShown += 12 } }.frame(maxWidth: .infinity)
            }
        }
        .overlay(alignment: .bottom) {
            if log.deleted != nil { UndoBar(text: "Fast deleted") { log.restore(context: context) } onEnd: { log.forgetDeleted() } }
        }
        .animation(Motion.arrive, value: log.deleted)
    }

    private func title(_ index: Int, _ days: [Int]) -> String {
        if index == 0 { return "This week" }
        if index == 1 { return "Last week" }
        let first = FastCalendar.date(ofDay: days[0]), last = FastCalendar.date(ofDay: days[6])
        return (first..<last).formatted(.interval.day().month(.abbreviated))
    }
}

/// Two or three facts side by side; one under the other when the text is very large.
struct FactRow: View {
    let facts: [(value: String, name: String)]
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        let isLarge = textSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm)) : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
        Card(padding: Theme.Spacing.md) {
            layout {
                ForEach(facts, id: \.name) { fact in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(fact.value).font(Theme.Typeface.number).foregroundStyle(Theme.ink)
                            .lineLimit(isLarge ? 2 : 1).minimumScaleFactor(0.55).contentTransition(.numericText())
                        Text(fact.name).font(Theme.Typeface.small).foregroundStyle(Theme.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }
}

/// One week: seven candles on a board.
struct WeekShelf: View {
    let days: [FastDay]
    let today: Int
    let active: Fast?
    let title: String
    let onDay: (Int) -> Void
    private let tallest: CGFloat = 96

    private var reached: Int { days.count(where: \.isReached) }

    var body: some View {
        Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                CardTitle(title)
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(reached) lit").font(Theme.Typeface.small.weight(.semibold)).foregroundStyle(reached > 0 ? Theme.honeyInk : Theme.secondary)
            }
            VStack(spacing: 0) {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Array(days.enumerated()), id: \.element.id) { index, day in cell(day, index) }
                }
                RoundedRectangle(cornerRadius: 4)
                    .fill(LinearGradient(colors: [Color(hex: 0xC99A6B), Color(hex: 0xA97646)], startPoint: .top, endPoint: .bottom))
                    .frame(height: 9)
                    .padding(.horizontal, -4)
                HStack(spacing: 0) {
                    ForEach(days) { day in
                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.mark)
                            .foregroundStyle(day.number == today ? Theme.onAccent : Theme.secondary)
                            .frame(width: 26, height: 26)
                            .background(day.number == today ? Theme.accent : .clear, in: .circle)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 7)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .accessibilityHidden(true)
            }
        }
    }

    private func cell(_ day: FastDay, _ index: Int) -> some View {
        let hours = min(24, day.length / 3600)
        return Button { onDay(day.number) } label: {
            ZStack(alignment: .bottom) {
                Color.clear
                if day.fasts.isEmpty {
                    if day.number == today, active != nil {
                        // The one that burns on the table has its place kept here.
                        RoundedRectangle(cornerRadius: 5).strokeBorder(Theme.honey, style: StrokeStyle(lineWidth: 1.6, dash: [4, 4])).frame(width: 22, height: 40).padding(.bottom, 2)
                    } else if day.number <= today {
                        Circle().fill(Theme.line).frame(width: 6, height: 6).padding(.bottom, 7)
                    }
                } else {
                    MiniCandle(height: tallest * hours / 24, width: 24, isLit: day.isReached, delay: 0.25 + Double(index) * 0.09)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: tallest + 34)
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(day.number > today)
        .accessibilityLabel(spoken(day))
    }

    private func spoken(_ day: FastDay) -> String {
        let name = day.date.formatted(.dateTime.weekday(.wide).day().month(.wide))
        guard !day.fasts.isEmpty else { return "\(name), no fast" }
        return "\(name), \(FastFormat.spoken(day.length))\(day.isReached ? ", burned to the end" : "")"
    }
}

/// Stays for six seconds.
struct UndoBar: View {
    let text: String
    let onUndo: () -> Void
    let onEnd: () -> Void

    var body: some View {
        HStack {
            Text(text).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
            Spacer()
            QuietButton(title: "Undo", action: onUndo)
        }
        .padding(.leading, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(Theme.float, in: .capsule)
        .shadow(color: .black.opacity(0.14), radius: 14, y: 5)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Size.tabBar + 44)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .task {
            try? await Task.sleep(for: .seconds(6))
            if !Task.isCancelled { onEnd() }
        }
    }
}
