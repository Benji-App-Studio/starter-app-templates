import SwiftUI

/// Contact, legal links, the app version, and the advanced settings that hold Delete all data.
struct HelpView: View {
    @Environment(\.openURL) private var openURL

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    var body: some View {
        AccountPage(title: "Help") {
            FormGroup {
                Button { openURL(contactURL) } label: {
                    AccountRowLabel(title: "Contact us", value: AppConfig.supportEmail, chevron: false)
                }
                Button { openURL(AppConfig.termsURL) } label: { AccountRowLabel(title: "Terms of use") }
                Button { openURL(AppConfig.privacyURL) } label: { AccountRowLabel(title: "Privacy policy") }
                AccountRowLabel(title: "Version", value: "\(AppConfig.version) (\(AppConfig.build))", chevron: false)
                    .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .padding(.top, Theme.Spacing.lg)

            FormGroup {
                NavigationLink { AdvancedSettingsView() } label: { AccountRowLabel(title: "Advanced settings") }
                    .buttonStyle(.plain)
            }
            .padding(.top, Theme.Spacing.section)
        }
    }
}
