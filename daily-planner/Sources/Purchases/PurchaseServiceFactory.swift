import Foundation

enum PurchaseServiceFactory {
    /// RevenueCat when a key is set in `Config/Secrets.xcconfig` and the package is linked. Without a key a
    /// test build buys from the mock, and a release build sells nothing.
    static func make() -> any PurchaseService {
        let key = (Bundle.main.object(forInfoDictionaryKey: "RevenueCatAPIKey") as? String ?? "")
            .trimmingCharacters(in: .whitespaces)
        #if canImport(RevenueCat)
        if !key.isEmpty {
            return RevenueCatPurchaseService(apiKey: key)
        }
        #endif
        #if DEBUG
        return MockPurchaseService()
        #else
        return NoPurchaseService()
        #endif
    }
}
