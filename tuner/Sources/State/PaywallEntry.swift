import Foundation

/// Which paywall opens from inside the app. One today: the plans, from a locked tuning, course or chord set, or Settings.
enum PaywallEntry: String, Identifiable {
    case plans

    var id: String { rawValue }
}
