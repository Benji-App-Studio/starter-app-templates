import SwiftUI

/// One month with what every day is. Days with bleeding stand on one band.
struct MonthGrid: View {
    let month: Day
    let info: [Day: CycleBook.Info]
    let today: Day
    /// Something is written on this day.
    var hasDew: (Day) -> Bool = { _ in false }
    /// Days after today can be tapped too.
    var opensAhead = true
    let onTap: (Day) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(Array(Day.weekdayLetters.enumerated()), id: \.offset) { _, letter in
                Text(letter).font(Theme.Typeface.mark).foregroundStyle(Theme.secondary).frame(height: 22).accessibilityHidden(true)
            }
            ForEach(Array(cells.enumerated()), id: \.offset) { index, day in
                if let day { cell(day, column: index % 7) } else { Color.clear.frame(height: 46).accessibilityHidden(true) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Where days ahead can't be tapped, the weeks after this one are left out.
    private var cells: [Day?] {
        let all = Day.grid(month: month)
        guard !opensAhead, let now = all.firstIndex(of: today) else { return all }
        return Array(all.prefix((now / 7 + 1) * 7))
    }

    private func cell(_ day: Day, column: Int) -> some View {
        let one = info[day] ?? .init(), isBleeding = one.isBleeding, isLikely = one.isExpectedPeriod
        let before = column > 0 && day.parts.day > 1 ? info[day - 1] : nil, after = column < 6 && day.parts.day < month.daysInMonth ? info[day + 1] : nil
        return Button { onTap(day) } label: {
            ZStack {
                if isBleeding { band(before?.isBleeding == true, after?.isBleeding == true).fill(Theme.rose) }
                if isLikely { band(before?.isExpectedPeriod == true, after?.isExpectedPeriod == true).fill(Theme.roseSoft) }
                if one.phase == .fertile { band(isGold(before), isGold(after)).fill(Theme.goldSoft) }
                if one.phase == .bloom { band(isGold(before), isGold(after)).fill(Theme.goldSoft); Circle().fill(Theme.gold).frame(width: 38, height: 38) }
                if day == today { Circle().strokeBorder(isBleeding ? Theme.onRose : Theme.ink, lineWidth: 2).frame(width: 38, height: 38) }
                Text("\(day.parts.day)")
                    .font(.system(.body, design: .serif, weight: day == today || isBleeding ? .bold : .medium))
                    .foregroundStyle(isBleeding ? Theme.onRose : one.phase == .bloom ? Theme.onGold : day > today ? Theme.ink.opacity(0.72) : Theme.ink)
                if hasDew(day) { Circle().fill(isBleeding ? Theme.onRose : Theme.leaf).frame(width: 5, height: 5).offset(y: 14) }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(!opensAhead && day > today)
        .accessibilityLabel(spoken(day, one))
    }

    private func isGold(_ info: CycleBook.Info?) -> Bool { info?.phase == .fertile || info?.phase == .bloom }

    private func band(_ left: Bool, _ right: Bool) -> Band { Band(goesLeft: left, goesRight: right) }

    private func spoken(_ day: Day, _ info: CycleBook.Info) -> String {
        var words = [day.spoken]
        if day == today { words.append("today") }
        if info.isBleeding { words.append("period") } else if info.isExpectedPeriod { words.append("period likely") } else if info.phase == .fertile { words.append("likely fertile") } else if info.phase == .bloom { words.append("likely ovulation") }
        if hasDew(day) { words.append("written") }
        return words.joined(separator: ", ")
    }
}

/// 38 high in the middle of the cell. Where it goes on it reaches the edge of the cell; where it ends it is round and leaves room.
nonisolated private struct Band: Shape {
    let goesLeft: Bool, goesRight: Bool

    func path(in box: CGRect) -> Path {
        let high: CGFloat = 38, gap = max(0, (box.width - high) / 2)
        let left = goesLeft ? box.minX - 0.5 : box.minX + gap, right = goesRight ? box.maxX + 0.5 : box.maxX - gap
        let a = goesLeft ? 0 : high / 2, b = goesRight ? 0 : high / 2
        return Path(roundedRect: CGRect(x: left, y: box.midY - high / 2, width: right - left, height: high), cornerRadii: .init(topLeading: a, bottomLeading: a, bottomTrailing: b, topTrailing: b))
    }
}
