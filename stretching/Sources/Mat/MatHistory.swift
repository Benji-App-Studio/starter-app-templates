import SwiftUI

/// Your classes as a mat: one stripe for each, in the order you did them.
struct MatHistory {
    let stripes: [MatStripe]
    /// Older stripes that are on the roll at the left end.
    let rolledUp: [MatStripe]

    /// `sessions` in any order. The newest `limit` stripes lie open, the others are rolled up.
    init(sessions: [ClassSession], limit: Int = 24) {
        let all = sessions.sorted { $0.startedAt < $1.startedAt }.map { session in
            MatStripe(color: Catalog.stretchClass(session.classID)?.category.thread ?? Theme.accent,
                      weight: Double(session.minutes))
        }
        stripes = Array(all.suffix(limit))
        rolledUp = Array(all.dropLast(limit))
    }

    /// How much of the open mat was there before its newest stripe.
    var beforeLast: Double {
        let total = stripes.reduce(0) { $0 + $1.weight }
        guard total > 0, let last = stripes.last else { return 0 }
        return 1 - last.weight / total
    }
}
