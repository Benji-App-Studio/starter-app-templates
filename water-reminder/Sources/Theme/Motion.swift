import SwiftUI

/// The tempo of the words. The water has its own movement and is never animated by these.
enum Motion {
    static let press = Animation.smooth(duration: 0.16)
    static let quick = Animation.smooth(duration: 0.28)
    /// Words that leave are gone before new ones come.
    static let leave = Animation.easeIn(duration: 0.18)
    static let arrive = Animation.smooth(duration: 0.55)
    static let amount = Animation.smooth(duration: 1.1)
    /// The stream needs this long to reach the water before the number moves.
    static let landing: Duration = .milliseconds(420)
    static let messageStays: Duration = .seconds(6)
}
