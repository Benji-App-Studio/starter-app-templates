import Foundation

/// Everything that opens over the four pages.
enum AppSheet: Identifiable, Hashable {
    /// Write one day.
    case day(Day)
    /// Mark the days of periods.
    case dates
    /// One pressed flower.
    case cycle(CycleBook.Cycle)
    case care
    case read(Article)
    case aboutCycle, reminders, look

    var id: Self { self }
}
