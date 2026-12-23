import Foundation

/// One Daily Zen card for a given day: its kind, words and painted header.
struct ZenCard: Identifiable, Hashable {
    enum Kind: String, CaseIterable {
        case quote, letter, motivation, reframe

        var title: String {
            switch self {
            case .quote: "Quote of the Day"
            case .letter: "Spread Gratitude"
            case .motivation: "Dose of Motivation"
            case .reframe: "Think Better"
            }
        }

        var art: String {
            switch self {
            case .quote: "zen-1"
            case .letter: "zen-2"
            case .motivation: "zen-3"
            case .reframe: "zen-4"
            }
        }
    }

    let kind: Kind
    /// Which item of its list, so a bookmark points at one card.
    let index: Int
    let text: String
    /// The author for quotes; a short lead-in for letters and reframes.
    let detail: String

    var id: String { key }
    var key: String { "\(kind.rawValue)-\(index)" }

    /// What gets shared or copied to a folder.
    var shareText: String {
        switch kind {
        case .quote, .motivation: "\u{201C}\(text)\u{201D} \u{2014} \(detail)"
        case .letter, .reframe: "\(detail)\n\n\(text)"
        }
    }

    /// The four cards for a day. The same day always shows the same cards.
    static func cards(for date: Date = .now, calendar: Calendar = .current) -> [ZenCard] {
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let quote = ZenLibrary.quotes[day % ZenLibrary.quotes.count]
        let letterIndex = day % ZenLibrary.letters.count
        let letter = ZenLibrary.letters[letterIndex]
        let motivation = ZenLibrary.motivation[day % ZenLibrary.motivation.count]
        let reframeIndex = day % ZenLibrary.reframes.count
        let reframe = ZenLibrary.reframes[reframeIndex]
        return [
            ZenCard(kind: .quote, index: day % ZenLibrary.quotes.count, text: quote.text, detail: quote.author),
            ZenCard(kind: .letter, index: letterIndex, text: letter.body, detail: letter.greeting),
            ZenCard(kind: .motivation, index: day % ZenLibrary.motivation.count, text: motivation.text, detail: motivation.author),
            ZenCard(kind: .reframe, index: reframeIndex, text: reframe.think, detail: "Instead of \u{201C}\(reframe.instead)\u{201D}, try:"),
        ]
    }
}
