import SwiftUI

/// Contact, legal links, the app version, and the advanced settings that hold Delete all data.
struct HelpView: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }

    /// Without a mail app the address goes to the clipboard, so the row never does nothing.
    private func contact() {
        openURL(contactURL) { opened in
            guard !opened else { return }
            UIPasteboard.general.string = AppConfig.supportEmail
            notice = Notice(title: "Address copied", message: "This iPhone has no mail app set up. Write to \(AppConfig.supportEmail) from where you read your mail.")
        }
    }

    var body: some View {
        AccountPage(title: "Help") {
            FormGroup {
                Button(action: contact) {
                    AccountRowLabel(title: "Contact us", value: AppConfig.supportEmail, chevron: false)
                }
                Button { openURL(AppConfig.termsURL) } label: { AccountRowLabel(title: "Terms of use") }
                Button { openURL(AppConfig.privacyURL) } label: { AccountRowLabel(title: "Privacy policy") }
                AccountRowLabel(title: "Version", value: "\(AppConfig.version) (\(AppConfig.build))", chevron: false)
                    .accessibilityElement(children: .combine)
            }
            .buttonStyle(PressStyle())
            .padding(.top, Theme.Spacing.md)

            FormGroup {
                Button { navigator.path.append(.advanced) } label: { AccountRowLabel(title: "Advanced settings") }
                    .buttonStyle(PressStyle())
            }
            .padding(.top, Theme.Spacing.section)
        }
        .noticeAlert($notice)
    }
}
