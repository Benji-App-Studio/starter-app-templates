import Foundation

/// One answer. `id` is what `AppModel.answers` stores; `isExclusive` ("None") clears the others.
/// The row shows at most one picture, picked in this order: `bars` (a level meter, such as 2 of 4),
/// `icon` (an `icon-<name>` asset), nothing. `tally` repeats a small icon under the title
/// ("4 glasses", "3 meals").
struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
    var icon: String?
    var bars: Bars?
    var tally: Tally?
    var isExclusive = false

    struct Bars: Hashable, Sendable {
        let level: Int
        let count: Int

        init(_ level: Int, of count: Int) {
            self.level = level
            self.count = count
        }
    }

    struct Tally: Hashable, Sendable {
        let icon: String
        let count: Int
    }
}
