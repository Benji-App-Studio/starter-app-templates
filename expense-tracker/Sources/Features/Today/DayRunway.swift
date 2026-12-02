import SwiftUI

/// The month runway: one ruled cell per day. Past days fill from the bottom with what they cost,
/// today is outlined in ink, future days wait as faint cells. The dotted line is the daily plan,
/// so a column poking above it is a day that ate into tomorrow. Columns grow when an expense lands.
struct DayRunway: View {
    let spentByDay: [Int]
    let dailyPlanCents: Int
    let todayIndex: Int
    let startLabel: String
    let endLabel: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var width: CGFloat = 0
    @ScaledMetric(relativeTo: .footnote) private var labelHeight: CGFloat = 20

    private static let gap = Theme.Size.runwayGap
    private static let labelWidth = Theme.Size.runwayLabel
    /// A spent day never draws shorter than this share, so small purchases still show.
    private static let minFill = 0.04

    private var height: CGFloat { Theme.Size.runway }
    private var count: Int { max(1, spentByDay.count) }
    /// The plan sits at half height at most, so a heavy day has room to show how heavy it was.
    private var scale: Double { Double(max(dailyPlanCents * 2, spentByDay.max() ?? 0, 1)) }

    private var days: [RunwayDay] {
        spentByDay.enumerated().map { index, cents in
            let phase: RunwayDay.Phase = index < todayIndex ? .past : index == todayIndex ? .today : .future
            let fill = phase == .future || cents == 0 ? 0 : min(1, max(Self.minFill, Double(cents) / scale))
            return RunwayDay(id: index, phase: phase, fill: fill, isOver: dailyPlanCents > 0 && cents > dailyPlanCents)
        }
    }

    private var columnWidth: CGFloat {
        max(2, (width - Self.gap * CGFloat(count - 1)) / CGFloat(count))
    }

    private var todayLabelX: CGFloat {
        let center = CGFloat(todayIndex) * (columnWidth + Self.gap) + columnWidth / 2
        return min(max(center - Self.labelWidth / 2, 0), max(width - Self.labelWidth, 0))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .bottom, spacing: Self.gap) {
                ForEach(days) { day in
                    RunwayColumn(day: day, height: height)
                }
            }
            .frame(height: height)
            .overlay(alignment: .top) {
                if dailyPlanCents > 0 {
                    DottedLine()
                        .stroke(Theme.planLine, style: Theme.Stroke.dotted)
                        .frame(height: Theme.Spacing.hairline)
                        .offset(y: height - height * Double(dailyPlanCents) / scale - 1)
                }
            }
            .animation(reduceMotion ? nil : Motion.count, value: spentByDay)
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { newWidth in
                width = newWidth
            }

            labels
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Month runway")
        .accessibilityValue(accessibilityValue)
    }

    private var labels: some View {
        ZStack(alignment: .topLeading) {
            if todayLabelX >= Self.labelWidth {
                Text(startLabel)
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Self.labelWidth, alignment: .leading)
            }
            Text("Today")
                .foregroundStyle(Theme.ink)
                .bold()
                .frame(width: Self.labelWidth)
                .offset(x: todayLabelX)
            if todayLabelX + Self.labelWidth <= width - Self.labelWidth {
                Text(endLabel)
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Self.labelWidth, alignment: .trailing)
                    .offset(x: width - Self.labelWidth)
            }
        }
        .font(Theme.Typeface.caption)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, minHeight: labelHeight, alignment: .topLeading)
    }

    private var accessibilityValue: String {
        let overDays = days.prefix(todayIndex + 1).count(where: \.isOver)
        let position = "Day \(todayIndex + 1) of \(count)"
        guard dailyPlanCents > 0 else { return position }
        return overDays == 0
            ? "\(position). No day over the daily plan so far."
            : "\(position). \(overDays == 1 ? "1 day" : "\(overDays) days") over the daily plan."
    }
}
