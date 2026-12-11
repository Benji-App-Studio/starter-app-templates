import Foundation

/// Sample social proof for onboarding and the paywall. These are placeholders written for the
/// template: replace them with real, permitted quotes from your own users before you ship, and
/// keep every claim one you can stand behind.
enum ShowcaseConfig {
    struct Fact: Identifiable, Hashable, Sendable {
        var id: String { title }
        let symbol: String
        let tint: Tint
        let title: String
        let text: String
    }

    struct Story: Identifiable, Hashable, Sendable {
        var id: Int { pair }
        /// Which sample portrait pair (1–3) sits above the quote.
        let pair: Int
        let quote: String
        let author: String
    }

    struct Review: Identifiable, Hashable, Sendable {
        var id: String { name }
        let name: String
        let art: String
        let text: String
    }

    static let facts: [Fact] = [
        Fact(symbol: "figure.mind.and.body", tint: .peach, title: "Muscles respond to use",
             text: "The face has more than forty muscles. Like any others, they respond to regular, gentle exercise."),
        Fact(symbol: "clock", tint: .sage, title: "A few minutes is enough",
             text: "Each routine takes about as long as brushing your teeth. Short sessions most days are what build the habit."),
    ]

    static let stories: [Story] = [
        Story(pair: 1, quote: "Seven minutes before bed has become the part of the day I look forward to. My face feels lighter and I sleep better for it.", author: "Sample quote — Anna, 28"),
        Story(pair: 2, quote: "I like that it is something I do with my own hands. The weekly photo keeps me honest about what has changed.", author: "Sample quote — Laurence, 54"),
        Story(pair: 3, quote: "I clench my jaw at work. The jaw and neck set is the first thing that has made me notice and let go.", author: "Sample quote — Sam, 41"),
    ]

    static let loaderHeading = "Made for a few calm minutes a day"
    static let loaderReviews: [Review] = [
        Review(name: "Sample review — Nate", art: Art.after(3), text: "Clear pictures, short routines. I actually keep it up."),
        Review(name: "Sample review — Alice", art: Art.after(1), text: "It relaxed my face, and the rest of me came along."),
    ]

    /// Under the picture on the notification page after the paywall.
    static let reminderDays = ["Day 1", "Day 14"]
    static let reminderLine = "Start with a routine you can keep"
    static let privacyLine = "Your answers, diary and photos are stored on this device only."
}
