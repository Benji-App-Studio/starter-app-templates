import Foundation

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Plans` (works with or without a key).
    case custom
}
