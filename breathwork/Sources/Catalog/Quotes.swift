import Foundation

/// A line for the home screen, one per day. Public-domain sayings.
enum Quotes {
    static let all: [(text: String, author: String)] = [
        ("It does not matter how slowly you go as long as you do not stop.", "Confucius"),
        ("Nothing in excess.", "Inscription at Delphi"),
        ("We are what we repeatedly do.", "Will Durant"),
        ("Well begun is half done.", "Aristotle"),
        ("The best way out is always through.", "Robert Frost"),
        ("Adopt the pace of nature: her secret is patience.", "Ralph Waldo Emerson"),
        ("Rest is not idleness.", "John Lubbock"),
    ]

    static func today(_ date: Date = .now) -> (text: String, author: String) {
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return all[day % all.count]
    }
}
