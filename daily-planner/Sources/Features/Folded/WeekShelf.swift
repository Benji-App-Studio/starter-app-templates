import SwiftUI

/// One week on its board: seven piles, a piece of cloth for each thing done.
struct WeekShelf: View {
    let days: [Date]
    let piles: Piles
    let today: Date
    let picked: Date?
    let onPick: (Date) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var stacked = false

    private static let most = 8

    var body: some View {
        let count = piles.count(days)
        let highest = min(days.map { piles.on($0).count }.max() ?? 0, Self.most)
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(count) folded").font(Theme.Typeface.subheadline.monospacedDigit()).foregroundStyle(Theme.secondary)
            }
            VStack(spacing: 0) {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(Array(days.enumerated()), id: \.element) { index, day in pile(day, column: index) }
                }
                .frame(height: max(CGFloat(highest) * 13 + 20, 46), alignment: .bottom)
                .padding(.horizontal, 6)
                RoundedRectangle(cornerRadius: 3)
                    .fill(Theme.wood)
                    .strokeBorder(Theme.woodEdge.opacity(0.7), lineWidth: 1)
                    .frame(height: 10)
                HStack(spacing: 4) {
                    ForEach(days, id: \.self) { day in
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.caption.weight(day == today ? .bold : .regular))
                            .foregroundStyle(day == today ? Theme.ink : Theme.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 6)
                .padding(.top, 5)
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .card()
        .onAppear { stacked = true }
    }

    private func pile(_ day: Date, column: Int) -> some View {
        let pieces = piles.on(day)
        return Button { onPick(day) } label: {
            VStack(spacing: 1) {
                if pieces.count > Self.most {
                    Text("+\(pieces.count - Self.most)").font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                }
                ForEach(Array(pieces.prefix(Self.most).enumerated()).reversed(), id: \.element.id) { level, piece in
                    RoundedRectangle(cornerRadius: 3.5)
                        .fill(piece.task.color.cloth)
                        .strokeBorder(piece.task.color.color, lineWidth: 1.4)
                        .frame(height: 12)
                        .padding(.horizontal, level.isMultiple(of: 2) ? 1 : 3)
                        .offset(y: stacked || reduceMotion ? 0 : -70)
                        .opacity(stacked ? 1 : 0)
                        .animation(reduceMotion ? Motion.still
                                   : .spring(duration: 0.42, bounce: 0.25).delay(Double(level) * 0.07 + Double(column) * 0.05), value: stacked)
                }
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .bottom)
            .padding(.top, 2)
            .background(picked == day ? Theme.sunk : .clear, in: .rect(cornerRadius: 6))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.96))
        .disabled(pieces.isEmpty)
        .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide).month().day())), \(pieces.count) folded")
    }

    private var title: String {
        if days.contains(today) { return "This week" }
        guard let first = days.first, let last = days.last else { return "" }
        return (first..<last).formatted(.interval.month(.abbreviated).day())
    }
}
