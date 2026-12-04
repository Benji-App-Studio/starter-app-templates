import Foundation

/// Every full-screen flow, opened from the + sheet, the dashboard or the profile.
enum MainSheet: Identifiable, Hashable {
    case actions
    case craving(overcame: Bool)
    case smoked
    case memory
    case breathe
    case motivation
    case substitutes
    case checkIn
    case checkInHistory
    case challenge
    case quitDate
    case profile
    case avatar
    case settings
    case paywall

    var id: String {
        switch self {
        case .craving(let overcame): "craving-\(overcame)"
        default: String(describing: self)
        }
    }
}
