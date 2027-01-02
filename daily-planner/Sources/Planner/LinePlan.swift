import Foundation

/// Works out a day: what hangs on the line and when, the free rope between, and how full it is.
struct LinePlan {
    let items: [LineItem]
    /// Minutes that are planned. Two things at the same time count once.
    let planned: Int
    /// Free minutes between getting up and going to bed.
    let free: Int
    let open: Int
    let done: Int

    static let shortestGap = 15

    init(tasks all: [PlannerTask], day: Date, wake: Int, bed: Int) {
        let tasks = Self.things(all, on: day)
        var items: [LineItem] = [.sun(minute: wake)]
        var end = wake
        var busy = 0
        var covered = Int.min
        var previous: PlannerTask?
        for task in tasks {
            if task.startMinute - end >= Self.shortestGap {
                items.append(.free(start: end, end: min(task.startMinute, max(bed, end))))
            }
            let clash = previous.flatMap { $0.endMinute > task.startMinute && $0.duration > 0 ? $0.title : nil }
            items.append(.cloth(task, clash: clash))
            busy += max(0, task.endMinute - max(task.startMinute, covered))
            covered = max(covered, task.endMinute)
            if previous == nil || task.endMinute >= (previous?.endMinute ?? 0) { previous = task }
            end = max(end, task.endMinute)
        }
        if bed - end >= Self.shortestGap { items.append(.free(start: end, end: bed)) }
        items.append(.moon(minute: bed))
        self.items = items.filter { if case .free(let start, let end) = $0 { end - start >= Self.shortestGap } else { true } }
        planned = busy
        free = self.items.reduce(0) { sum, item in
            if case .free(let start, let end) = item { sum + end - start } else { sum }
        }
        done = tasks.filter { $0.isDone(on: day) }.count
        open = tasks.count - done
    }

    /// The row where Lumi stands. In a short gap it already waits at the next thing; before getting up
    /// and after bedtime it stands nowhere.
    func standing(at now: Int) -> Int? {
        guard let first = items.first, let last = items.last, now >= first.start, now < last.start else { return nil }
        return items.firstIndex { $0.start <= now && now < $0.end }
            ?? items.firstIndex { $0.start > now }.flatMap { $0 < items.count - 1 ? $0 : nil }
    }

    /// Free minutes that are still to come.
    func free(after now: Int) -> Int {
        items.reduce(0) { sum, item in
            if case .free(let start, let end) = item { sum + max(0, end - max(start, now)) } else { sum }
        }
    }

    /// "1 thing", "3 things": said by VoiceOver for a day.
    static func countText(_ things: [PlannerTask]) -> String {
        things.count == 1 ? "1 thing" : "\(things.count) things"
    }

    /// The things of one day in time order, without the two posts.
    static func things(_ all: [PlannerTask], on day: Date) -> [PlannerTask] {
        all.filter { $0.anchor == nil && $0.occurs(on: day) }
            .sorted { ($0.startMinute, $0.createdAt) < ($1.startMinute, $1.createdAt) }
    }

    /// When the day starts and ends: the two posts, or the times from Settings if a post is gone.
    static func ends(_ all: [PlannerTask], on day: Date, wake: Int, bed: Int) -> (wake: Int, bed: Int) {
        func post(_ anchor: TaskAnchor) -> Int? {
            all.first { $0.anchor == anchor && $0.occurs(on: day) }?.startMinute
        }
        let up = post(.rise) ?? wake
        return (up, max(post(.windDown) ?? bed, up + 60))
    }

    /// The first free time of `length` minutes on a day, from `after` on, at a five-minute mark.
    /// Nil when nothing fits before bedtime.
    static func firstFree(_ length: Int, in tasks: [PlannerTask], after: Int, bed: Int) -> Int? {
        var start = (after + 4) / 5 * 5
        for task in tasks where task.endMinute > start && task.duration > 0 {
            if task.startMinute - start >= length { break }
            start = (task.endMinute + 4) / 5 * 5
        }
        return start + length <= bed ? start : nil
    }
}
