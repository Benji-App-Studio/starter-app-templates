/// The pages of the first run, in order.
enum FirstRunStep: Int, CaseIterable {
    case welcome, feeling, tryIt, goals, longBreath, remind, ready

    var next: FirstRunStep? { FirstRunStep(rawValue: rawValue + 1) }
    var previous: FirstRunStep? { FirstRunStep(rawValue: rawValue - 1) }
}
