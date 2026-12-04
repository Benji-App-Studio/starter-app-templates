import Foundation

/// The three pages of the onboarding paywall, in order.
enum PaywallPage: Hashable {
    /// "We give you 7 days free so you can get ranked" over the body map and a rank card.
    case offer
    /// "When works best?" for the trial-ending reminder.
    case reminder
    /// The trial timeline and both plans, with the close button.
    case plans
}
