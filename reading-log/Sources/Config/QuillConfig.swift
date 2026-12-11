import Foundation

/// What Quill says on its own tab. The lines are sums anyone can check, not claims about health.
nonisolated enum QuillConfig {
    static let tips = [
        "Ten pages a day is a 300-page book every month.",
        "Twenty minutes a day adds up to about 120 hours of reading in a year.",
        "A book in your bag gets read. A book on the shelf waits.",
        "Stopping mid-chapter makes it easier to pick the book up again.",
        "Writing one line about a book helps you remember the rest.",
        "The best time to read is the time you already have: a commute, a queue, the last half hour of the day.",
        "It is fine to put a book down. There is a shelf for that.",
    ]

    /// The tip for today: the same all day, a new one tomorrow.
    static var todaysTip: String {
        tips[DayKey.today % tips.count]
    }
}
