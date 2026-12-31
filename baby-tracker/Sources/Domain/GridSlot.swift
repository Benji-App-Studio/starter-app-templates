import Foundation

/// Where one entry stands in a day column of the 24-hour grid: its share of the day from top to bottom,
/// and its lane when others happen at the same time.
struct GridSlot: Identifiable {
    /// A moment without a length still gets a bar this long.
    private static let shortest: TimeInterval = 15 * 60

    let entry: LogEntry
    let top: Double
    let bottom: Double
    var lane = 0
    var lanes = 1

    var id: UUID { entry.id }

    static func slots(on day: Date, _ entries: [LogEntry], now: Date = .now) -> [GridSlot] {
        let span = DayStats.span(of: day)
        var slots = DayStats.within(span, entries, now: now).map { entry in
            let from = max(entry.start, span.start)
            let to = min(max(entry.finish(at: now), from.addingTimeInterval(shortest)), span.end)
            return GridSlot(entry: entry, top: from.timeIntervalSince(span.start) / span.duration,
                            bottom: to.timeIntervalSince(span.start) / span.duration)
        }.sorted { $0.top < $1.top }
        var first = 0, ends: [Double] = []
        for index in slots.indices {
            if let last = ends.max(), slots[index].top >= last {
                close(&slots, first..<index, lanes: ends.count)
                first = index
                ends = []
            }
            if let free = ends.firstIndex(where: { $0 <= slots[index].top }) {
                slots[index].lane = free
                ends[free] = slots[index].bottom
            } else {
                slots[index].lane = ends.count
                ends.append(slots[index].bottom)
            }
        }
        close(&slots, first..<slots.count, lanes: ends.count)
        return slots
    }

    private static func close(_ slots: inout [GridSlot], _ range: Range<Int>, lanes: Int) {
        for index in range { slots[index].lanes = max(1, lanes) }
    }
}
