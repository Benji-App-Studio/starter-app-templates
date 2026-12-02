import StoreKit
import SwiftUI

/// Terms, Privacy, Rate the app, Contact us and the version.
struct SettingsAboutSection: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        SettingsSection(title: "About") {
            SettingsButton(title: "Terms of use", symbol: "doc.text", accessory: "arrow.up.right", action: openTerms)
            SettingsButton(title: "Privacy policy", symbol: "hand.raised", accessory: "arrow.up.right", action: openPrivacy)
            SettingsButton(title: "Rate the app", symbol: "star", action: rate)
            SettingsButton(title: "Contact us", symbol: "envelope", accessory: "arrow.up.right", action: contact)
            SettingsRowContent(title: "Version", symbol: "info.circle", value: "\(AppConfig.version) (\(AppConfig.build))")
                .accessibilityElement(children: .combine)
        }
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }

    private func rate() {
        requestReview()
    }

    private func contact() {
        if let url = AppConfig.contactURL { openURL(url) }
    }
}
