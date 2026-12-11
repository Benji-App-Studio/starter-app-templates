import Foundation

/// Which upgrade sheet is open over the app.
enum PaywallEntry: String, Identifiable {
    case plans, offer

    var id: String { rawValue }
}
