import StoreKit
import SwiftUI

/// Terms, Privacy, Rate the app, Contact us and the version.
struct SettingsAboutGroup: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        SettingsGroup(title: "About") {
            SettingsButtonRow(symbol: "doc.text", title: "Terms of use", accessory: "arrow.up.right", action: openTerms)
            SettingsButtonRow(symbol: "hand.raised", title: "Privacy policy", accessory: "arrow.up.right", action: openPrivacy)
            SettingsButtonRow(symbol: "star", title: "Rate the app", accessory: nil, action: rate)
            SettingsButtonRow(symbol: "envelope", title: "Contact us", accessory: "arrow.up.right", action: contact)
            SettingsRowLayout(symbol: "info.circle", title: "Version", showsDivider: false) {
                Text("\(AppConfig.version) (\(AppConfig.build))")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
            }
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
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") {
            openURL(url)
        }
    }
}
