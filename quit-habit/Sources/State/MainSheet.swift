import SwiftData

/// Every full-screen flow, opened from the + menu, the dashboard, the profile or another flow.
enum MainSheet: Identifiable, Hashable {
    case actions
    case craving(overcame: Bool)
    case smoked
    case memory
    case post
    case breathe
    case motivation
    case substitutes
    case checkIn
    case checkInHistory
    /// A new challenge, or an existing one to change.
    case challenge(editing: PersistentIdentifier?)
    case quitDate
    case profile
    case avatar
    case settings
    case paywall

    var id: Self { self }
}
