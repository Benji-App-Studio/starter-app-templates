import StoreKit
import SwiftData
import SwiftUI

/// Settings from the Profile gear: goals and diary, appearance, subscription, help and legal, and
/// deleting data. Debug builds add sample data and a full reset.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.modelContext) private var context
    @State private var notice: Notice?
    @State private var showsManage = false
    @State private var showsDiary = false
    @State private var showsUpsell = false
    @State private var confirmsDelete = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    header("My profile")
                    NavigationLink { GoalsView() } label: {
                        SettingsRow(title: "My goals", subtitle: "\(model.dailyTarget) Cal a day")
                    }
                    Button { showsDiary = true } label: {
                        SettingsRow(title: "Diary settings", subtitle: "Water, fasting and meals")
                    }
                    Menu {
                        Picker("Appearance", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                    } label: {
                        SettingsRow(title: "Appearance", subtitle: model.appearance.title, trailing: "chevron.up.chevron.down")
                    }
                    header("Subscription")
                    if model.entitled {
                        SettingsRow(title: "Premium", subtitle: "Thank you for your support", trailing: "checkmark.seal.fill")
                    } else {
                        Button { showsUpsell = true } label: {
                            SettingsRow(title: "Unlock Premium", subtitle: "Your plan, recipes and coaching", trailing: "lock.fill")
                        }
                    }
                    Button { Task { notice = await store.restore() } } label: {
                        SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchase")
                    }
                    .disabled(store.isWorking)
                    Button { showsManage = true } label: { SettingsRow(title: "Manage subscription") }
                    header("Other")
                    Button { openURL(AppConfig.contactURL) } label: { SettingsRow(title: "Contact us") }
                    Button { requestReview() } label: { SettingsRow(title: "Rate \(AppConfig.name)") }
                    ShareLink(item: "I'm tracking my meals with \(AppConfig.name). Join me!") {
                        SettingsRow(title: "Invite friends", trailing: "square.and.arrow.up")
                    }
                    Button { openURL(AppConfig.termsURL) } label: { SettingsRow(title: "Terms of use") }
                    Button { openURL(AppConfig.privacyURL) } label: { SettingsRow(title: "Privacy policy") }
                    Button { confirmsDelete = true } label: {
                        SettingsRow(title: "Delete all my data", trailing: "trash", titleColor: Theme.over)
                    }
                    .padding(.top, Theme.Spacing.md)
                    #if DEBUG
                    header("Development")
                    Button { loadSample() } label: { SettingsRow(title: "Load sample data") }
                    Button {
                        try? SampleData.deleteAll(in: context)
                        store.resetMock()
                        model.reset()
                        dismiss()
                    } label: {
                        SettingsRow(title: "Reset to first launch", titleColor: Theme.over)
                    }
                    #endif
                    Text("Version \(AppConfig.version) (\(AppConfig.build))")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, Theme.Spacing.lg)
                }
                .buttonStyle(PressStyle())
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Theme.card.ignoresSafeArea())
            .tint(Theme.ink)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .sheet(isPresented: $showsDiary) { DiarySettingsSheet() }
            .sheet(isPresented: $showsUpsell) { UpsellSheet() }
            .confirmationDialog("Delete all your data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteAll() }
            } message: {
                Text("Food, water, activity and weight entries are removed from this iPhone. This cannot be undone.")
            }
            .noticeAlert($notice)
        }
    }

    private func header(_ title: String) -> some View {
        Text(title)
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.muted)
            .padding(.top, Theme.Spacing.lg)
            .padding(.leading, Theme.Spacing.xxs)
            .accessibilityAddTraits(.isHeader)
    }

    private func deleteAll() {
        do {
            try SampleData.deleteAll(in: context)
            notice = Notice(title: "Data deleted", message: "Your diary is empty again.")
        } catch {
            notice = Notice(title: "Could not delete", message: "Try again.")
        }
    }

    private func loadSample() {
        do {
            try SampleData.load(into: context)
            notice = Notice(title: "Sample data loaded", message: "Twelve days of meals, water, activities and weigh-ins.")
        } catch {
            notice = Notice(title: "Could not load sample data", message: "Try again.")
        }
    }
}
