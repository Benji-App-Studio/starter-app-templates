import Foundation

/// The one card shown over the shop, if any.
enum ShopCard: Equatable {
    case purchase(Ware)
    case notEnough(Ware)
    case paywall
}
