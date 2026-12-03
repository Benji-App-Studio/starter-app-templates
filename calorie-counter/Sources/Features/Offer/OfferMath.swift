import Foundation

/// The wheel's discount, from real prices when both plans loaded, else the configured figure.
enum OfferMath {
    static func discountPercent(store: PurchaseStore) -> Int {
        guard let yearly = store.plan(.yearly), let offer = store.plan(.offer), yearly.price > 0 else {
            return PaywallConfig.wheelDiscount
        }
        let ratio = NSDecimalNumber(decimal: offer.price / yearly.price).doubleValue
        return Int(((1 - ratio) * 100).rounded())
    }
}
