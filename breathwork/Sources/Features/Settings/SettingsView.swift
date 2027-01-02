import StoreKit
import SwiftData
import SwiftUI

/// Everything that can be set, in rounded groups on one page.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var asksDelete = false
    @State private var asksReset = false

    var body: some View {
        @Bindable var model = model
        @Bindable var profile = profile
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                RemindersGroup()
                CardGroup(title: "What it is for") { GoalChips() }
                SoundChoices()
                CardGroup(title: "The light in the room") {
                    ChoiceRow(options: Backdrop.allCases, title: \.title, selection: $profile.backdrop)
                }
                CardGroup(title: "Theme") {
                    ChoiceRow(options: Appearance.allCases, title: \.title, selection: $model.appearance)
                }
                CardGroup(title: "Apple Health") {
                    Toggle("Save mindful minutes", isOn: $profile.healthOn).frame(minHeight: Theme.Size.tap)
                    Text("Writes each finished session to Apple Health. Nothing is read.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                CardGroup(title: "Subscription") {
                    SettingsValue(title: "Status", value: model.entitled ? "Active" : "Not subscribed")
                    Divider()
                    SettingsRow(title: store.isWorking ? "Looking for purchases…" : "Restore purchases", symbol: "arrow.clockwise") {
                        Task { notice = await store.restore() }
                    }
                    .disabled(store.isWorking)
                    Divider()
                    SettingsRow(title: "Manage subscription", symbol: "creditcard") { showsManage = true }
                }
                CardGroup(title: "About") {
                    SettingsRow(title: "Rate the app", symbol: "star") { requestReview() }
                    Divider()
                    SettingsRow(title: "Contact us", symbol: "envelope") { if let url = URL(string: "mailto:\(AppConfig.supportEmail)") { openURL(url) } }
                    Divider()
                    SettingsRow(title: "Terms of use", symbol: "doc.text") { openURL(AppConfig.termsURL) }
                    Divider()
                    SettingsRow(title: "Privacy policy", symbol: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Divider()
                    SettingsValue(title: "Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }
                data
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.page)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Text("Settings").font(Theme.Typeface.title).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                Spacer()
                SheetCloseButton { dismiss() }
            }
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.md)
            .background(Theme.page)
        }
        .tint(Theme.accent)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .preferredColorScheme(model.appearance.colorScheme)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .onChange(of: profile.healthOn) { _, isOn in if isOn { askHealth() } }
        .confirmationDialog("Delete everything?", isPresented: $asksDelete, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) {
                Task {
                    await DataWipe.wipe(context, profile: profile)
                    model.picked = nil
                    dismiss()
                }
            }
        } message: {
            Text("Your book, your long breaths, your reminders, your favorites and your answers are deleted. This cannot be undone. Apple Health is not touched.")
        }
        .confirmationDialog("Start over?", isPresented: $asksReset, titleVisibility: .visible) {
            Button("Start over", role: .destructive) {
                Task {
                    await DataWipe.wipe(context, profile: profile)
                    profile.reset()
                    store.resetMock()
                    dismiss()
                    model.reset()
                }
            }
        } message: {
            Text("Everything is deleted and the first page comes back.")
        }
    }

    private var data: some View {
        CardGroup(title: "Data") {
            Text("What you do here stays on this iPhone.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            Divider()
            SettingsRow(title: "Delete everything", symbol: "trash", color: Theme.danger) { asksDelete = true }
            #if DEBUG
            Divider()
            SettingsRow(title: "Add sample data (test builds only)", symbol: "wand.and.stars") {
                SampleData.load(into: context, profile: profile)
                dismiss()
            }
            Divider()
            SettingsRow(title: "Reset app (test builds only)", symbol: "arrow.counterclockwise", color: Theme.danger) { asksReset = true }
            #endif
        }
    }

    /// The switch goes back when Apple Health does not take our minutes.
    private func askHealth() {
        Task {
            if !MindfulMinutes.isAvailable {
                profile.healthOn = false
                notice = Notice(title: "No Apple Health", message: "This device does not have Apple Health.")
            } else if await MindfulMinutes.requestAccess(), MindfulMinutes.canSave {
                return
            } else {
                profile.healthOn = false
                notice = Notice(title: "Apple Health is off",
                                message: "Allow \(AppConfig.name) to write Mindful Minutes in the Health app, then switch this on again.")
            }
        }
    }
}
