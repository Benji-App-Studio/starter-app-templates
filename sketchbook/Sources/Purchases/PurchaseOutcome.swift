import Foundation

enum PurchaseOutcome: Equatable {
    case purchased
    case cancelled
    case failed(String)
}
