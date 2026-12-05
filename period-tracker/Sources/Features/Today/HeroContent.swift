import Foundation

/// The words in the Today hero for one state.
struct HeroContent {
    let kicker: String
    let headline: String
    let detail: String?
    /// Pink headline during a period, a late period and pregnancy, as the reference.
    let isAccent: Bool
    let buttonTitle: String
}
