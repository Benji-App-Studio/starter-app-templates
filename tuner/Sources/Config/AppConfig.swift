import Foundation

/// Identity and links, read from `Config/App.xcconfig` through Info.plist so a buyer edits one file.
/// The fallbacks only apply if a key goes missing from the build.
enum AppConfig {
    static let name = info("CFBundleDisplayName") ?? "Starter App"
    static let version = info("CFBundleShortVersionString") ?? "1.0.0"
    static let build = info("CFBundleVersion") ?? "1"
    static let supportEmail = info("SupportEmail") ?? "support@example.com"
    static let termsURL = link(info("TermsURL") ?? "example.com/terms")
    static let privacyURL = link(info("PrivacyURL") ?? "example.com/privacy")
    /// Accent as 0xRRGGBB for light and dark appearance, from `ACCENT_LIGHT` / `ACCENT_DARK`.
    static let accentLight = hex(info("AccentLight")) ?? 0x2F5D50
    static let accentDark = hex(info("AccentDark")) ?? 0x7FB8A6
    /// RevenueCat entitlement identifier that unlocks the app.
    static let entitlementID = "pro"

    /// "Contact us": a mail draft to the support address with the app name as the subject.
    static var contactURL: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [URLQueryItem(name: "subject", value: "\(name) feedback")]
        return components.url
    }

    private static func info(_ key: String) -> String? {
        let value = (Bundle.main.object(forInfoDictionaryKey: key) as? String)?
            .trimmingCharacters(in: .whitespaces)
        return value?.isEmpty == false ? value : nil
    }

    /// The xcconfig stores links without a scheme because it reads "//" as a comment.
    private static func link(_ value: String) -> URL {
        let full = value.hasPrefix("http") ? value : "https://\(value)"
        return URL(string: full) ?? URL(string: "https://example.com")!
    }

    private static func hex(_ value: String?) -> UInt32? {
        guard let value else { return nil }
        return UInt32(value.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16)
    }
}
