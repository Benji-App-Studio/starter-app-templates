import SwiftUI

/// The whole day as one rope.
struct LineDay: View {
    let plan: LinePlan
    let day: Date
    /// Minutes of now on this day; nil on any other day.
    let now: Int?
    let isPast: Bool
    /// How heavy the line is: 1 is a good day, more sags deeper.
    let load: CGFloat
    let wind: Int
    let travel: CGFloat
    let arriving: UUID?
    let namespace: Namespace.ID
    let onLanded: () -> Void
    let onOpen: (PlannerTask) -> Void
    let onToggle: (PlannerTask) -> Void
    let onAdd: (Int) -> Void
    let onPost: (TaskAnchor) -> Void

    var body: some View {
        let items = plan.items
        let standing = now.flatMap(plan.standing)
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                row(item, index: index, now: index == standing ? part(of: item) : nil)
                    .background {
                        // The words stand in the upper half, on the sky of their own hour.
                        LinearGradient(stops: [.init(color: Sky.color(at: item.start), location: 0.55),
                                               .init(color: Sky.color(at: index + 1 < items.count ? items[index + 1].start : item.start), location: 1)],
                                       startPoint: .top, endPoint: .bottom)
                    }
                    .id(item.id)
            }
        }
    }

    @ViewBuilder
    private func row(_ item: LineItem, index: Int, now part: Double?) -> some View {
        // The rope leaves the sun on the right, so odd rows take it from the right and even ones from the left.
        let side: RopeSide = index.isMultiple(of: 2) ? .leading : .trailing
        switch item {
        case .sun(let minute):
            LinePost(isMorning: true, minute: minute, side: .trailing, asleep: now.map { $0 < minute } ?? false,
                     travel: travel) { onPost(.rise) }
        case .cloth(let task, let clash):
            ClothRow(task: task, day: day, clash: clash, aside: aside(task), side: side, load: load, now: part,
                     travel: travel, wind: wind, order: index, arrives: arriving == task.id, onLanded: onLanded,
                     onOpen: { onOpen(task) }, onToggle: { onToggle(task) })
                .matchedTransitionSource(id: task.id, in: namespace)
        case .free(let start, let end):
            LineStretch(side: side, sag: 3, now: part, travel: travel) {
                FreeStretch(start: start, end: end, isOver: isPast || (now ?? start) >= end, lumi: part.map { side == .leading ? $0 : 1 - $0 }, sag: 3) {
                    onAdd(min(max(start, ((now ?? start) + 4) / 5 * 5), end))
                }
            }
        case .moon(let minute):
            LinePost(isMorning: false, minute: minute, side: side, asleep: now.map { $0 >= minute } ?? false,
                     travel: travel) { onPost(.windDown) }
        }
    }

    private func aside(_ task: PlannerTask) -> String? {
        guard let first = plan.items.first, let last = plan.items.last else { return nil }
        if task.startMinute < first.start { return "Before you get up" }
        return task.startMinute >= last.start ? "After bedtime" : nil
    }

    private func part(of item: LineItem) -> Double {
        guard let now else { return 0 }
        return min(max(Double(now - item.start) / Double(max(item.end - item.start, 1)), 0), 1)
    }
}
