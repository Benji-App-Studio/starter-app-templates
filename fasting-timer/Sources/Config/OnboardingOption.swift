import Foundation

/// One answer. `id` is what `AppModel.answers` stores; `isExclusive` ("None") clears the others.
/// The row shows at most one picture, picked in this order: `bars` (a 1–4 level meter),
/// `icon` (an `icon-<name>` asset), nothing. `tally` repeats a small icon under the title
/// ("4 glasses", "3 meals").
struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
    var icon: String?
    var bars: Int?
    var tally: Tally?
    var isExclusive = false

    struct Tally: Hashable, Sendable {
        let icon: String
        let count: Int
    }
}
