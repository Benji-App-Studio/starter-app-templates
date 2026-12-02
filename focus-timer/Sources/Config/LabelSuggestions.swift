import Foundation

/// Starting labels per onboarding `purpose` answer. The user's own recent labels take over as
/// they accumulate.
enum LabelSuggestions {
    static let byPurpose: [String: [String]] = [
        "study": ["Reading", "Problem set", "Revision", "Lecture notes"],
        "work": ["Deep work", "Writing", "Planning", "Inbox"],
        "creative": ["Drawing", "Writing", "Practice", "Editing"],
        "mixed": ["Deep work", "Reading", "Admin", "Learning"],
    ]
    /// Used when the label field is empty and there is nothing to suggest.
    static let fallback = "Focus"
    static let limit = 6
    /// How many of the user's own labels lead the list.
    static let recentLimit = 4

    /// Recent labels first, then the defaults for the purpose, six at most.
    static func suggested(purpose: String?, recent: [String]) -> [String] {
        let defaults = byPurpose[purpose ?? "mixed"] ?? byPurpose["mixed"] ?? []
        let merged = recent + defaults.filter { !recent.contains($0) }
        return Array(merged.prefix(limit))
    }
}
