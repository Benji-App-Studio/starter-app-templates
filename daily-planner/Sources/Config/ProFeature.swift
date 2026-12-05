import Foundation

/// One row of the paywall's Free vs Pro table. Only features Dayline really has and really gates.
struct ProFeature: Identifiable {
    var id: String { title }
    let title: String
    let symbol: String
    let free: Bool
}
