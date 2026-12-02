import StoreKit
import SwiftData
import SwiftUI

/// Settings set on the journal page, not in a stock form: serif headings with ruled lines under
/// them. The journal's own part leads with the daily reminder exactly as it will arrive, then its
/// switch and hour; below come the rows every template keeps (Theme, Status, Restore, Manage
/// subscription, Terms, Privacy, Rate, Contact, Version), erasing data, and debug tools.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(ReminderStore.self) private var reminders
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var reminderOn = false
    @State private var isTurningOn = false
    @State private var showsReminderTime = false
    @State private var permission: ReminderPermissionMode?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsErase = false
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var model = model
        let hour = reminders.hour(answer: model.answer("checkInTime"))
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                PageHeader(title: "Settings")

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    SectionLabel(title: "Journal")
                    ReminderPreview(hour: hour)
                    VStack(alignment: .leading, spacing: 0) {
                        SettingsLine(systemImage: reminders.isEnabled ? "bell" : "bell.slash") {
                            Toggle(isOn: $reminderOn) {
                                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                    Text("Daily reminder")
                                    Text(reminderDetail(hour: hour))
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .tint(Theme.accent)
                            .disabled(isTurningOn)
                        }
                        if reminders.isEnabled && reminders.access == .denied {
                            SettingsRow(title: "Allow notifications in iOS Settings", systemImage: "gear", trailingImage: "arrow.up.right", action: openSystemSettings)
                        }
                        SettingsRow(title: "Reminder time", systemImage: "clock", value: DayKey.hour(hour), trailingImage: "chevron.right") {
                            showsReminderTime = true
                        }
                    }
                }

                SettingsGroup(title: "Appearance") {
                    SettingsLine(systemImage: "circle.lefthalf.filled") {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text("Theme")
                                .accessibilityHidden(true)
                            Spacer(minLength: Theme.Spacing.xs)
                            // A menu with its own label, so the value and its symbol end on the same
                            // right edge as every other row's value (a menu Picker pads itself inward).
                            Menu {
                                Picker("Theme", selection: $model.appearance) {
                                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                                }
                            } label: {
                                HStack(spacing: Theme.Spacing.xs) {
                                    Text(model.appearance.title)
                                        .font(Theme.Typeface.callout)
                                        .foregroundStyle(Theme.secondary)
                                        .lineLimit(1)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(Theme.Typeface.caption.weight(.semibold))
                                        .foregroundStyle(Theme.muted)
                                }
                                .frame(minHeight: Theme.Size.tapTarget)
                                .contentShape(.rect)
                            }
                            .accessibilityLabel("Theme")
                            .accessibilityValue(model.appearance.title)
                        }
                    }
                }

                SettingsGroup(title: "Subscription") {
                    SettingsValue(title: "Status", systemImage: "checkmark.seal", value: model.entitled ? "Active" : "Not subscribed")
                    SettingsRow(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise", action: restore)
                        .disabled(store.isWorking)
                    SettingsRow(title: "Manage subscription", systemImage: "creditcard", trailingImage: "chevron.right") { showsManage = true }
                }

                SettingsGroup(title: "About") {
                    SettingsRow(title: "Terms of use", systemImage: "doc.text", trailingImage: "arrow.up.right") { openURL(AppConfig.termsURL) }
                    SettingsRow(title: "Privacy policy", systemImage: "hand.raised", trailingImage: "arrow.up.right") { openURL(AppConfig.privacyURL) }
                    SettingsRow(title: "Rate the app", systemImage: "star") { requestReview() }
                    SettingsRow(title: "Contact us", systemImage: "envelope", trailingImage: "arrow.up.right", action: contact)
                    SettingsValue(title: "Version", systemImage: "info.circle", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                SettingsGroup(title: "Data") {
                    SettingsRow(title: "Erase all check-ins", systemImage: "eraser", isDestructive: true) { confirmsErase = true }
                        .confirmationDialog("Erase every check-in?", isPresented: $confirmsErase, titleVisibility: .visible) {
                            Button("Erase", role: .destructive, action: eraseAll)
                        } message: {
                            Text("All moods, tags and notes on this device are deleted. This cannot be undone.")
                        }
                }

                #if DEBUG
                SettingsGroup(title: "Development") {
                    SettingsRow(title: "Load sample data", systemImage: "square.grid.3x3") { SampleData.load(into: context) }
                    SettingsRow(title: "Reset app", systemImage: "arrow.counterclockwise", isDestructive: true) { confirmsReset = true }
                        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                            Button("Reset", role: .destructive, action: reset)
                        } message: {
                            Text("Clears onboarding and the mock subscription. Your check-ins stay.")
                        }
                }
                #endif
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.page)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.paper)
        .onAppear { reminderOn = reminders.isEnabled }
        .task { await reminders.refreshAccess() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await reminders.refreshAccess() } }
        }
        .onChange(of: reminderOn) { _, isOn in toggleReminder(isOn, hour: hour) }
        .sensoryFeedback(.success, trigger: reminders.isEnabled) { old, new in !old && new }
        .sheet(isPresented: $showsReminderTime, onDismiss: syncSwitch) { ReminderTimeSheet() }
        .sheet(item: $permission, onDismiss: syncSwitch) { mode in
            ReminderPermissionView(hour: hour, mode: mode) { _ in permission = nil }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Theme.paper)
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }

    private func reminderDetail(hour: Int) -> String {
        guard reminders.isEnabled else { return "A quiet nudge to check in" }
        if reminders.access == .denied {
            return "Set for \(DayKey.hour(hour)), but notifications are off in iOS Settings, so it cannot arrive"
        }
        return "Every day at \(DayKey.hour(hour))"
    }

    /// Opens a mail to the support address from `Config/App.xcconfig`; with no mail app, says where to write.
    private func contact() {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = AppConfig.supportEmail
        parts.queryItems = [URLQueryItem(name: "subject", value: "\(AppConfig.name) feedback")]
        let fallback = Notice(title: "No mail app found", message: "Write to \(AppConfig.supportEmail) from any mail app.")
        guard let url = parts.url else {
            notice = fallback
            return
        }
        openURL(url) { accepted in
            if !accepted { notice = fallback }
        }
    }

    /// Turning the switch on never shows the system prompt cold. With notifications already allowed
    /// it schedules at once; otherwise the pre-prompt (or the denied state) opens, and the switch
    /// follows whatever the person decides there.
    private func toggleReminder(_ isOn: Bool, hour: Int) {
        guard isOn != reminders.isEnabled else { return }
        guard isOn else {
            reminders.disable()
            return
        }
        isTurningOn = true
        Task {
            defer { isTurningOn = false }
            await reminders.refreshAccess()
            guard reminders.access == .allowed else {
                permission = ReminderPermissionMode(access: reminders.access)
                return
            }
            if await !reminders.turnOn(hour: hour) {
                reminderOn = false
                notice = Notice(title: "Reminder not set", message: "iOS did not take the reminder. Turn the switch on again in a moment.")
            }
        }
    }

    /// After a reminder sheet closes, the switch shows what actually happened.
    private func syncSwitch() {
        reminderOn = reminders.isEnabled
    }

    private func eraseAll() {
        context.deleteAllCheckIns()
        DraftStore.clearAll()
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func reset() {
        store.resetMock()
        model.reset()
        DraftStore.clearAll()
    }

    private func openSystemSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}
