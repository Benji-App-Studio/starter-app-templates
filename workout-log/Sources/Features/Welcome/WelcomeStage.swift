import Foundation

/// The welcome pages after the paywall, in order. A buyer starts at `celebration`; someone who closed
/// the paywall starts at `name`.
enum WelcomeStage: Hashable {
    /// "Welcome to Pro" with Kip cheering; moves on by itself.
    case celebration
    /// The big "PRO" splash.
    case splash
    case tour(ProTourPage)
    /// "Welcome, name. Your profile is ready."
    case name
    /// "Your first 30 days".
    case firstDays

    /// Pro pages sit on the violet backdrop; the last two use the app's own background.
    var isHero: Bool {
        switch self {
        case .celebration, .splash, .tour: true
        case .name, .firstDays: false
        }
    }

    /// The dock's button; nil on the page that moves on by itself.
    var buttonTitle: String? {
        switch self {
        case .celebration: nil
        case .splash: "Let's go"
        case .tour(let page): page.buttonTitle
        case .name: "Continue"
        case .firstDays: "Let's go"
        }
    }
}
