enum AwardRule: Hashable {
    /// Reached the daily goal on this many days.
    case goalDays(Int)
    /// Walked this percent of the goal in one day.
    case goalPercent(Int)
    /// Reached the goal this many days in a row.
    case streak(Int)
    /// Walked this many steps in one day.
    case daySteps(Int)
    /// Walked this many steps since the first day counted.
    case lifetime(Int)
    /// Reached the goal on all seven days of a calendar week.
    case perfectWeek
}
