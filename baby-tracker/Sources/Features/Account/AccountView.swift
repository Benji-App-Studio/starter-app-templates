import StoreKit
import SwiftUI

/// The account root: Family, Settings, Subscription and Help, then sharing and rating.
/// Every base row lives one level down: restore, manage, terms, privacy, contact, version, delete data,
/// and the debug sample data and reset rows (Help, then Advanced settings).
struct AccountView: View {
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        NavigationStack {
            AccountPage(title: "Account", showsLargeTitle: true) {
                FormGroup {
                    NavigationLink { FamilyView() } label: { AccountRowLabel(title: "Family") }
                    NavigationLink { SettingsView() } label: { AccountRowLabel(title: "Settings") }
                    NavigationLink { AccountSubscriptionView() } label: { AccountRowLabel(title: "Subscription") }
                    NavigationLink { HelpView() } label: { AccountRowLabel(title: "Help") }
                }
                .buttonStyle(.plain)

                AccountSectionTitle(text: "Share & rate")
                FormGroup {
                    ShareLink(item: URL(string: "https://apps.apple.com")!,
                              message: Text("I track feeds, sleep and diapers with \(AppConfig.name).")) {
                        AccountActionLabel(title: "Share \(AppConfig.name) with friends")
                    }
                    Button { requestReview() } label: {
                        AccountActionLabel(title: "Rate \(AppConfig.name) on the App Store")
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }
}
