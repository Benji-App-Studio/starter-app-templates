import StoreKit
import SwiftData
import SwiftUI

/// The account tab: the family with everyone's own row, then settings, subscription and help, then
/// sharing and rating.
struct AccountView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \Baby.createdAt) private var babies: [Baby]

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ListSection(title: "Family") {
                    ForEach(babies) { baby in
                        Button { navigator.sheet = .child(baby) } label: {
                            FamilyRow(profile: .baby(baby), name: baby.name,
                                      detail: Format.age(birth: baby.birthDate, isBorn: baby.isBorn, now: model.today))
                        }
                    }
                    Button { navigator.sheet = .parent } label: {
                        FamilyRow(profile: .parent, name: model.parentTitle, detail: "Your profile")
                    }
                    Button { navigator.sheet = .addChild } label: { AccountActionLabel(title: "Add child") }
                }
                FormGroup {
                    ToggleRow(label: "Track your own health", detail: "Recovery, sleep and mood, on a page of your own.", isOn: $model.tracksPostpartum)
                }
                ListSection(title: "App") {
                    row("Settings", "Units, look and reminders", "gearshape", .settings)
                    row("Subscription", model.planLine, "star", .subscription)
                    row("Help", "Contact, privacy and your data", "questionmark.circle", .help)
                }
                ListSection(title: "Share and rate") {
                    ShareLink(item: AppConfig.storeURL, message: Text("I track feeds, sleep and diapers with \(AppConfig.name).")) {
                        AccountActionLabel(title: "Share \(AppConfig.name) with friends")
                    }
                    Button { requestReview() } label: { AccountActionLabel(title: "Rate \(AppConfig.name) on the App Store") }
                }
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .background(Theme.background)
    }

    private func row(_ title: String, _ subtitle: String, _ symbol: String, _ page: Page) -> some View {
        Button { navigator.path.append(page) } label: { AccountRowLabel(title: title, subtitle: subtitle, symbol: symbol) }
    }
}
