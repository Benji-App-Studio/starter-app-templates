import Foundation

/// Which paywall opens from inside the app. One today; an enum so a second (an offer) can be added.
enum PaywallEntry: String, Identifiable {
    case plans

    var id: String { rawValue }
}
