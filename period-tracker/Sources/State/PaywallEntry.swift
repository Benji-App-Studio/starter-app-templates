import Foundation

/// Why the paywall opened from inside the app. The paywall is the same; the reason picks the line
/// under the headline.
enum PaywallEntry: String, Identifiable {
    case plans, routine, report

    var id: String { rawValue }
}
