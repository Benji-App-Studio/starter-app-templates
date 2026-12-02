import Foundation

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The printed-statement paywall in `Features/Paywall` (works with or without a key).
    case custom
}
