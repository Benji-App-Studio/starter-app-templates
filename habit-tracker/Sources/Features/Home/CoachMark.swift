import Foundation

/// One page of the Home tips shown once, after the first habit is added.
struct CoachMark: Identifiable {
    var id: String { title }
    let title: String
    let message: String
    let symbol: String

    static let all = [
        CoachMark(title: "Log with one tap", message: "Tap + on a card to add one, or the circle to check it off.", symbol: "plus.circle.fill"),
        CoachMark(title: "Open the habit page", message: "Tap a card for the big ring, memos and stats.", symbol: "hand.tap.fill"),
        CoachMark(title: "More quick actions", message: "Touch and hold a card to skip today, hide or archive it.", symbol: "ellipsis.circle.fill"),
        CoachMark(title: "Quick filter", message: "Use the All pill to show unmet habits or one time of day.", symbol: "line.3.horizontal.decrease.circle.fill"),
    ]
}
