import StoreKit
import SwiftData
import SwiftUI

/// The Settings tab: the Pro banner, notifications, customization, advanced, the subscription
/// rows every template keeps, about, data, and in debug builds Load sample data and Reset app.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview

    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var deletes = 0
    @State private var loads = 0

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ProBanner()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section("General") {
                    NavigationLink { NotificationSettingsView() } label: {
                        SettingsLabel(title: "Notifications & Alerts", symbol: "bell.fill", color: .coral)
                    }
                    NavigationLink { CustomizationView() } label: {
                        SettingsLabel(title: "Customization", symbol: "paintpalette.fill", color: .plum)
                    }
                    NavigationLink { AdvancedView() } label: {
                        SettingsLabel(title: "Advanced", symbol: "slider.horizontal.3", color: .teal)
                    }
                }

                Section("Subscription") {
                    Button { Task { notice = await store.restore() } } label: {
                        SettingsLabel(title: store.isWorking ? "Restoring…" : "Restore purchases",
                                      symbol: "arrow.clockwise", color: .sage)
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: {
                        SettingsLabel(title: "Manage subscription", symbol: "creditcard.fill", color: .indigo)
                    }
                }

                Section("Help & Feedback") {
                    Button { if let url = AppConfig.contactURL { openURL(url) } } label: {
                        SettingsLabel(title: "Contact us", symbol: "envelope.fill", color: .apricot)
                    }
                    Button { requestReview() } label: {
                        SettingsLabel(title: "Rate \(AppConfig.name)", symbol: "star.fill", color: .butter)
                    }
                    Button { openURL(AppConfig.termsURL) } label: {
                        SettingsLabel(title: "Terms of use", symbol: "doc.text.fill", color: .indigo)
                    }
                    Button { openURL(AppConfig.privacyURL) } label: {
                        SettingsLabel(title: "Privacy policy", symbol: "hand.raised.fill", color: .teal)
                    }
                    LabeledContent {
                        Text("\(AppConfig.version) (\(AppConfig.build))").monospacedDigit()
                    } label: {
                        SettingsLabel(title: "Version", symbol: "info.circle.fill", color: .sage)
                    }
                }

                Section {
                    Button(role: .destructive) { confirmsDelete = true } label: {
                        Label("Delete all tasks", systemImage: "trash")
                            .foregroundStyle(Theme.danger)
                    }
                } footer: {
                    Text("Your plan lives only on this iPhone. No account, no cloud.")
                }

                #if DEBUG
                Section("Development") {
                    Button {
                        SampleData.load(into: context, wake: model.wakeMinute, bed: model.bedMinute)
                        TaskActions.save(context)
                        loads += 1
                    } label: {
                        Label("Load sample data", systemImage: "wand.and.stars")
                    }
                    Button(role: .destructive) { confirmsReset = true } label: {
                        Label("Reset onboarding", systemImage: "arrow.counterclockwise")
                            .foregroundStyle(Theme.danger)
                    }
                }
                #endif
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .confirmationDialog("Delete all tasks?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    TaskActions.deleteAll(context: context)
                    deletes += 1
                }
            } message: {
                Text("Every task, repeat and inbox item is removed from this iPhone. This cannot be undone.")
            }
            .confirmationDialog("Reset onboarding?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    store.resetMock()
                    model.reset()
                }
            } message: {
                Text("Shows onboarding again and clears the test subscription. Tasks stay.")
            }
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sensoryFeedback(.warning, trigger: deletes)
        .sensoryFeedback(.success, trigger: loads)
    }
}
