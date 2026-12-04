import Foundation

/// Which paywall screen opens from inside the app.
enum PaywallEntry: String, Identifiable {
    case plans, offer

    var id: String { rawValue }
}
