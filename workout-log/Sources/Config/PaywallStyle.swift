import Foundation

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key), with our close button on top.
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}
