import Foundation

/// App-wide settings a non-coder edits. The display name lives in `Config/App.xcconfig`.
enum AppConfig {
    static let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Starter App"
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    static let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    static let supportEmail = "support@example.com"
    static let termsURL = URL(string: "https://example.com/terms")!
    static let privacyURL = URL(string: "https://example.com/privacy")!
    /// RevenueCat entitlement identifier that unlocks the app.
    static let entitlementID = "pro"
}
