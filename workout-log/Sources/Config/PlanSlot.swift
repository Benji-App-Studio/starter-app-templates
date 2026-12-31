/// One place in a training day: the movement, and an exercise to try before the movement's own list.
struct PlanSlot: Sendable {
    let pattern: MovePattern
    var first: String?

    init(_ pattern: MovePattern, first: String? = nil) {
        self.pattern = pattern
        self.first = first
    }

    var choices: [String] { [first].compactMap(\.self) + pattern.choices }
}
