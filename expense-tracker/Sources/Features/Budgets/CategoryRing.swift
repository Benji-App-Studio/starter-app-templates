import SwiftUI

/// The month's budget as one ring: each category owns an arc as long as its limit, drawn faint,
/// and fills it with what it has spent. A category past its limit fills its arc in the over color.
struct CategoryRing: View {
    let summary: PeriodSummary

    /// Gap between two arcs, measured along the ring.
    private static let gap: CGFloat = 4

    var body: some View {
        Canvas { context, size in
            let stroke = Theme.Stroke.ring
            let radius = (min(size.width, size.height) - stroke) / 2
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
                context.stroke(arc, with: .color(tint.opacity(0.28)), lineWidth: stroke)

                if filled > 0 {
                    var fill = Path()
                    fill.addArc(center: center, radius: radius, startAngle: .radians(start), endAngle: .radians(start + filled), clockwise: false)
                    context.stroke(fill, with: .color(spent > limit ? Theme.over : tint), lineWidth: stroke)
                }
                start += length
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Category budgets")
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: String {
        let over = SpendingCategory.all.filter { category in
            let limit = summary.limits[category.id] ?? 0
            return limit > 0 && (summary.spentByCategory[category.id] ?? 0) > limit
        }
        return over.isEmpty
            ? "Every category is within its limit"
            : "Over the limit: \(over.map(\.label).formatted(.list(type: .and)))"
    }
}
