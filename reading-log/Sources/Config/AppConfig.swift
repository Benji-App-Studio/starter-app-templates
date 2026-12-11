import Foundation

/// Identity and links, read from `Config/App.xcconfig` through Info.plist so a buyer edits one file.
/// The fallbacks only apply if a key goes missing from the build.
nonisolated enum AppConfig {
    static let name = info("CFBundleDisplayName") ?? "Shelfmark"
    static let version = info("CFBundleShortVersionString") ?? "1.0.0"
    static let build = info("CFBundleVersion") ?? "1"
    static let supportEmail = info("SupportEmail") ?? "support@example.com"
    static let termsURL = link(info("TermsURL") ?? "example.com/terms")
    static let privacyURL = link(info("PrivacyURL") ?? "example.com/privacy")
    /// Accent of the default look as 0xRRGGBB, from `ACCENT_LIGHT` / `ACCENT_DARK`.
    static let accentLight = hex(info("AccentLight")) ?? 0xB9472A
    static let accentDark = hex(info("AccentDark")) ?? 0xF08A63
    /// RevenueCat entitlement identifier that unlocks PRO.
    static let entitlementID = "pro"
    /// The mascot's name, used in onboarding and empty states.
    static let mascotName = "Quill"

    static var contactURL: URL? {
        let subject = "\(name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(supportEmail)?subject=\(subject)")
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
