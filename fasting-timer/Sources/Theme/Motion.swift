import SwiftUI

/// The tempo of words and cards. Candle, light and table move by their own `Glide`s and are never animated by these.
enum Motion {
    static let press = Animation.smooth(duration: 0.16)
    static let quick = Animation.smooth(duration: 0.28)
    /// Words that leave are gone before new ones come.
    static let leave = Animation.easeIn(duration: 0.2)
    /// Words on the table: the old ones go up and are gone before the new ones come from below.
    static func words(_ reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(
            insertion: .offset(y: 26).combined(with: .opacity).animation(arrive.delay(0.2)),
            removal: .offset(y: -46).combined(with: .opacity).animation(leave))
    }

    /// Buttons at the foot: down and away, and up again.
    static func foot(_ reduceMotion: Bool, height: CGFloat) -> AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .offset(y: height).animation(slide.delay(0.16)), removal: .offset(y: height).animation(.easeIn(duration: 0.24)))
    }

    static let arrive = Animation.smooth(duration: 0.55)
    static let slide = Animation.spring(duration: 0.5, bounce: 0.08)
    static let amount = Animation.smooth(duration: 0.8)
}
