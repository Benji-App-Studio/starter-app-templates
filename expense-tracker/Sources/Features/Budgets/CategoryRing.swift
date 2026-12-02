import SwiftUI

/// The month's budget as one ring: each category owns an arc as long as its limit, drawn faint,
/// and fills it with what it has spent. A category past its limit fills its arc in the over color.
/// An ink tick across each arc marks where its fill should be by today, so a fill running past its
/// tick is a category spending ahead of the month.
struct CategoryRing: View {
    let summary: PeriodSummary
    /// Share of the month that should be spent by today, 0...1.
    let paceShare: Double

    private static let gap = Theme.Size.ringGap

    var body: some View {
        Canvas { context, size in
            let stroke = Theme.Stroke.ring
            // Room outside the arcs for the pace ticks, so they are not cut at the edge.
            let radius = (min(size.width, size.height) - stroke) / 2 - Theme.Size.paceMark / 4
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let arcs = SpendingCategory.all.compactMap { category -> (SpendingCategory, Int, Int)? in
                let limit = summary.limits[category.id] ?? 0
                return limit > 0 ? (category, limit, summary.spentByCategory[category.id] ?? 0) : nil
            }
            let total = arcs.reduce(0) { $0 + $1.1 }

            guard total > 0 else {
                var ring = Path()
                ring.addArc(center: center, radius: radius, startAngle: .zero, endAngle: .degrees(360), clockwise: false)
                context.stroke(ring, with: .color(Theme.track), lineWidth: stroke)
                return
            }

            let gapAngle = arcs.count > 1 ? Double(Self.gap / radius) : 0
            var start = -Double.pi / 2
            for (category, limit, spent) in arcs {
                let length = Double(limit) / Double(total) * 2 * .pi
                let drawn = max(0, length - gapAngle)
                let filled = min(drawn, Double(spent) / Double(limit) * drawn)
                let tint = Theme.tint(for: category)

                var arc = Path()
                arc.addArc(center: center, radius: radius, startAngle: .radians(start), endAngle: .radians(start + drawn), clockwise: false)
                context.stroke(arc, with: .color(Theme.faintTint(for: category)), lineWidth: stroke)

                if filled > 0 {
                    var fill = Path()
                    fill.addArc(center: center, radius: radius, startAngle: .radians(start), endAngle: .radians(start + filled), clockwise: false)
                    context.stroke(fill, with: .color(spent > limit ? Theme.over : tint), lineWidth: stroke)
                }

                let tickAngle = start + drawn * min(1, max(0, paceShare))
                let reach = stroke / 2 + Theme.Size.paceMark / 4
                var tick = Path()
                tick.move(to: CGPoint(x: center.x + (radius - reach) * cos(tickAngle), y: center.y + (radius - reach) * sin(tickAngle)))
                tick.addLine(to: CGPoint(x: center.x + (radius + reach) * cos(tickAngle), y: center.y + (radius + reach) * sin(tickAngle)))
                context.stroke(tick, with: .color(Theme.ink), lineWidth: Theme.Stroke.paceMark)
                start += length
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Category budgets")
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: String {
        var over: [String] = []
        var ahead: [String] = []
        for category in SpendingCategory.all {
            let limit = summary.limits[category.id] ?? 0
            let spent = summary.spentByCategory[category.id] ?? 0
            guard limit > 0 else { continue }
            if spent > limit {
                over.append(category.label)
            } else if Double(spent) > Double(limit) * paceShare {
                ahead.append(category.label)
            }
        }
        var parts = [over.isEmpty
            ? "Every category is within its limit"
            : "Over the limit: \(over.formatted(.list(type: .and)))"]
        if !ahead.isEmpty {
            parts.append("ahead of today's plan: \(ahead.formatted(.list(type: .and)))")
        }
        return parts.joined(separator: ", ")
    }
}
