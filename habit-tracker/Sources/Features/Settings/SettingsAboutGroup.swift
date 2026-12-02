import StoreKit
import SwiftUI

/// Terms, Privacy, Rate, Contact and Version, set into one key.
struct SettingsAboutGroup: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        SettingsGroup(title: "About") {
            Button(action: openTerms) {
                SettingsLine(title: "Terms of use", symbol: "doc.text") {
                    RowArrow(symbol: "arrow.up.right")
                }
            }
            .buttonStyle(PressStyle())
            Button(action: openPrivacy) {
                SettingsLine(title: "Privacy policy", symbol: "hand.raised") {
                    RowArrow(symbol: "arrow.up.right")
                }
            }
            .buttonStyle(PressStyle())
            Button(action: rate) {
                SettingsLine(title: "Rate the app", symbol: "star")
            }
            .buttonStyle(PressStyle())
            Button(action: contact) {
                SettingsLine(title: "Contact us", symbol: "envelope") {
                    RowArrow(symbol: "arrow.up.right")
                }
            }
            .buttonStyle(PressStyle())
            SettingsLine(title: "Version", symbol: "info.circle") {
                Text("\(AppConfig.version) (\(AppConfig.build))")
                    .font(Theme.Typeface.caption)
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
        if let url = AppConfig.contactURL { openURL(url) }
    }
}
