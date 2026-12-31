import Foundation

/// A titled message for a plain OK alert (purchase errors, restore results).
struct Notice: Equatable {
    let title: String
    let message: String
}
