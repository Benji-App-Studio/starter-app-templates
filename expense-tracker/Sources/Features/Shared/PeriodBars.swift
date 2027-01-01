import SwiftUI

/// The sum of one period, for a bar.
struct PeriodBar: Identifiable {
    let period: Period
    let amount: Double
    let isOpen: Bool
    var id: Date { period.start }
}

/// A few periods next to each other, drawn with the same strokes as the tally. A line marks the budget.
struct PeriodBars: View {
    let title: String
    let values: [PeriodBar]
    var color: Color = Theme.accent
    var limit: Double?
    var select: ((PeriodBar) -> Void)?

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = 0.0

    private let height: CGFloat = 110
    private var top: Double { max(values.map(\.amount).max() ?? 0, limit ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            GroupTitle(title)
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                ForEach(values) { bar in
                    Button { select?(bar) } label: { column(bar) }
                        .buttonStyle(PressStyle())
                        .allowsHitTesting(select != nil)
                }
            }
            .background(alignment: .top) {
                if let limit, limit > 0 {
                    Line()
                        .stroke(Theme.secondary, style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                        .frame(height: 1)
                        .offset(y: 20 + height * (1 - limit / top))
                        .accessibilityHidden(true)
                }
            }
            .card()
            if let limit, limit > 0 {
                Text("The line is the budget, \(model.money(limit)) \(model.frequency.each).")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear { withAnimation(reduceMotion ? nil : Motion.notes.delay(0.15)) { grown = 1 } }
    }

    private func column(_ bar: PeriodBar) -> some View {
        let isOver = limit.map { bar.amount > $0 + 0.004 } ?? false
        return VStack(spacing: 4) {
            Text(short(bar.amount))
                .font(Theme.Typeface.micro.monospacedDigit())
                .foregroundStyle(bar.isOpen ? Theme.ink : Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 16)
            ZStack(alignment: .bottom) {
                Color.clear
                StrokeBar(color: isOver ? Theme.over : color)
                    .opacity(bar.isOpen ? 1 : 0.55)
                    .frame(height: max(height * bar.amount / top * grown, bar.amount > 0 ? 3 : 0))
            }
            .frame(height: height)
            Text(name(bar.period))
                .font(Theme.Typeface.micro)
                .fontWeight(bar.isOpen ? .semibold : .medium)
                .foregroundStyle(bar.isOpen ? Theme.ink : Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(bar.period.title(now: model.today))
        .accessibilityValue(model.money(bar.amount))
    }

    private func short(_ amount: Double) -> String {
        amount >= 10_000
            ? amount.formatted(.number.notation(.compactName).precision(.significantDigits(1...3)))
            : amount.formatted(.number.precision(.fractionLength(0)).rounded(rule: .toNearestOrAwayFromZero))
    }

    private func name(_ period: Period) -> String {
        switch period.frequency {
        case .day, .week, .fortnight: period.start.formatted(.dateTime.month(.defaultDigits).day())
        case .month: period.start.formatted(.dateTime.month(.abbreviated))
        case .year: period.start.formatted(.dateTime.year())
        }
    }
}

/// A bar made of upright strokes.
private struct StrokeBar: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            let step = Theme.Stroke.tick + Theme.Stroke.tickGap
            let count = max(Int((size.width + Theme.Stroke.tickGap) / step), 1)
            let start = (size.width - CGFloat(count) * step + Theme.Stroke.tickGap) / 2
            for index in 0..<count {
                let stroke = CGRect(x: start + CGFloat(index) * step, y: 0, width: Theme.Stroke.tick, height: size.height)
                context.fill(Path(roundedRect: stroke, cornerRadius: Theme.Stroke.tick / 2), with: .color(color))
            }
        }
    }
}

private nonisolated struct Line: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
