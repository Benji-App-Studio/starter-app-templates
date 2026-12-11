import Foundation

/// The banner shown at the top when an achievement is earned.
struct Toast: Identifiable, Equatable {
    let id = UUID()
    let achievement: Achievement
}
