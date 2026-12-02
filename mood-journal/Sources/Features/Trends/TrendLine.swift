import SwiftUI

/// The mood line, hand-drawn over five faint washes, one per mood (great at the top, awful at the
/// bottom), so the height of a day reads as a colour too: a soft ink line through the logged days,
/// each dot in its mood's colour, today ringed. A missed day ends a run, so gaps stay gaps. With
/// nothing written the washes, rules and dates still show the range waiting to be filled.
struct TrendLine: View {
    let points: [TrendPoint]
    let range: TrendRange
    let today: String

    var body: some View {
        Canvas { context, size in
            let plotLeft = TrendMetrics.side + TrendMetrics.labelGutter
            let plotWidth = size.width - plotLeft - TrendMetrics.side
            let plotHeight = size.height - TrendMetrics.top - TrendMetrics.bottom
            let step = points.count > 1 ? plotWidth / CGFloat(points.count - 1) : 0
            let x = { (index: Int) in plotLeft + CGFloat(index) * step }
            let y = { (score: Double) in TrendMetrics.top + CGFloat((5 - score) / 4) * plotHeight }
            let label = Font.system(size: TrendMetrics.labelSize, weight: .medium)
            let right = size.width - TrendMetrics.side

            let bandTop = TrendMetrics.top - TrendMetrics.bandOverhang
            let bandBottom = TrendMetrics.top + plotHeight + TrendMetrics.bandOverhang
            context.drawLayer { layer in
                layer.clip(to: Path(roundedRect: CGRect(x: plotLeft, y: bandTop, width: right - plotLeft, height: bandBottom - bandTop), cornerRadius: TrendMetrics.bandRadius))
                for mood in Mood.allCases {
                    let score = Double(mood.rawValue)
                    let top = max(bandTop, y(score + 0.5))
                    let bottom = min(bandBottom, y(score - 0.5))
                    layer.fill(Path(CGRect(x: plotLeft, y: top, width: right - plotLeft, height: bottom - top)), with: .color(Theme.mood(mood).opacity(Theme.Opacity.band)))
                }
            }

            for mood in [Mood.great, .okay, .awful] {
                var rule = Path()
                rule.move(to: CGPoint(x: plotLeft, y: y(Double(mood.rawValue))))
                rule.addLine(to: CGPoint(x: right, y: y(Double(mood.rawValue))))
                context.stroke(rule, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: Theme.Size.hairline, dash: mood == .okay ? TrendMetrics.dashes : []))
                context.draw(
                    Text(mood.label).font(label).foregroundStyle(Theme.muted),
                    at: CGPoint(x: plotLeft - TrendMetrics.labelGap, y: y(Double(mood.rawValue))),
                    anchor: .trailing
                )
            }

            var runs: [[CGPoint]] = []
            var run: [CGPoint] = []
            for (index, point) in points.enumerated() {
                if let score = point.score {
                    run.append(CGPoint(x: x(index), y: y(score)))
                } else if !run.isEmpty {
                    runs.append(run)
                    run = []
                }
            }
            if !run.isEmpty { runs.append(run) }
            for run in runs where run.count > 1 {
                context.stroke(SmoothPath.path(through: run), with: .color(Theme.ink.opacity(TrendMetrics.lineOpacity)), style: StrokeStyle(lineWidth: TrendMetrics.lineWidth, lineCap: .round))
            }

            let dense = points.count > 14
            let radius = points.count <= 7 ? TrendMetrics.dotWeek : (points.count <= 31 ? TrendMetrics.dotMonth : TrendMetrics.dotQuarter)
            for (index, point) in points.enumerated() {
                guard let score = point.score else { continue }
                let isToday = point.day == today
                let center = CGPoint(x: x(index), y: y(score))
                let color = Theme.mood(Mood(average: score))
                let r = dense && !isToday ? TrendMetrics.dotDense : (isToday ? radius + TrendMetrics.todayGrowth : radius)
                let dot = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
                context.fill(dot, with: .color(color))
                if isToday {
                    context.stroke(dot, with: .color(Theme.ink), lineWidth: TrendMetrics.todayRing)
                } else if !dense {
                    context.stroke(dot, with: .color(Theme.paper), lineWidth: TrendMetrics.dotRing)
                }
            }

            let every = points.count <= 7 ? 1 : Int((Double(points.count) / 5).rounded(.up))
            for (index, point) in points.enumerated() {
                let isLast = index == points.count - 1
                let clears = CGFloat(points.count - 1 - index) * step >= TrendMetrics.lastLabelClearance
                guard isLast || (index % every == 0 && clears) else { continue }
                let isToday = point.day == today
                let text = points.count <= 7 ? DayKey.weekday(point.day) : DayKey.short(point.day)
                let anchor: UnitPoint = index == 0 ? .bottomLeading : (isLast ? .bottomTrailing : .bottom)
                context.draw(
                    Text(text)
                        .font(isToday ? label.weight(.semibold) : label)
                        .foregroundStyle(isToday ? Theme.ink : Theme.muted),
                    at: CGPoint(x: x(index), y: size.height - TrendMetrics.baseline),
                    anchor: anchor
                )
            }
        }
        .frame(height: TrendMetrics.height)
        .accessibilityElement()
        .accessibilityLabel("Mood line")
        .accessibilityValue(summary)
    }

    /// The line in words, for VoiceOver: the range, how much of it was written, the average, which
    /// way it went (first half against second half), and the high and low points.
    private var summary: String {
        let logged = points.filter { $0.score != nil }
        let scores = logged.compactMap(\.score)
        guard !scores.isEmpty else { return "Last \(range.label), nothing written" }
        let unit = range == .quarter ? "weeks" : "days"
        let average = scores.reduce(0, +) / Double(scores.count)
        var parts = [
            range == .quarter ? "Last \(range.label) as weekly averages" : "Last \(range.label)",
            "\(scores.count) of \(points.count) \(unit) written",
            "average \(Mood(average: average).label.lowercased())",
        ]
        if scores.count >= 4 {
            let half = scores.count / 2
            let first = scores.prefix(half).reduce(0, +) / Double(half)
            let second = scores.suffix(half).reduce(0, +) / Double(half)
            let change = second - first
            parts.append(abs(change) < TrendMetrics.steadyBand
                ? "steady"
                : "\(change > 0 ? "rising" : "falling") from \(Mood(average: first).label.lowercased()) to \(Mood(average: second).label.lowercased())")
        }
        if let high = logged.max(by: { ($0.score ?? 0) < ($1.score ?? 0) }), let low = logged.min(by: { ($0.score ?? 0) < ($1.score ?? 0) }),
           let highScore = high.score, let lowScore = low.score, highScore != lowScore {
            parts.append("highest \(Mood(average: highScore).label.lowercased()) on \(DayKey.short(high.day))")
            parts.append("lowest \(Mood(average: lowScore).label.lowercased()) on \(DayKey.short(low.day))")
        }
        return parts.joined(separator: ", ")
    }
}
