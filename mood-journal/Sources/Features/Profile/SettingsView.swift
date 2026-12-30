import StoreKit
import SwiftData
import SwiftUI

/// Settings: account, purchases, colour theme, passcode, reminders, feedback, sharing, legal and
/// deleting your data.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(ReminderStore.self) private var reminders
    @Environment(PasscodeStore.self) private var passcode
    @Environment(ProfileStore.self) private var profile
    @Environment(FeelingStore.self) private var feelings
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    @State private var editsProfile = false
    @State private var picksTheme = false
    @State private var setsPasscode = false
    @State private var requestsFeature = false
    @State private var confirmsDelete = false
    @State private var notice: Notice?
    /// What the switches and the time show. A change here asks the stores; `sync` brings back their answer.
    @State private var passcodeOn = false
    @State private var reminderOn = false
    @State private var hour = ReminderConfig.defaultHour

    var body: some View {
        List {
            Group {
                Section("Account") {
                    Button { editsProfile = true } label: { row("My account", symbol: "person.fill", tint: Theme.success) }
                }
                Section("Purchases") {
                    if model.entitled {
                        Label("Subscription active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Theme.success)
                        Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                            row("Manage subscription", symbol: "creditcard.fill", tint: Theme.success)
                        }
                    } else {
                        Button { model.presentsPaywall = true } label: { row(TrialInfo.days(store) > 0 ? "Start free trial" : "Subscribe", symbol: "sparkles", tint: Theme.success) }
                    }
                    Button {
                        Task { notice = await store.restore() }
                    } label: { row("Restore purchases", symbol: "arrow.clockwise", tint: Theme.success, chevron: false) }
                }
                Section("Color theme") {
                    Button { picksTheme = true } label: {
                        row(model.appearance == .system ? "Same as system" : model.appearance.title,
                            symbol: "paintpalette.fill", tint: Theme.Tint.roseInk)
                    }
                }
                Section("Passcode") {
                    Toggle(isOn: $passcodeOn) {
                        label("Ask for a passcode", symbol: "shield.fill", tint: Theme.gold)
                    }
                    .tint(Theme.success)
                    Button { setsPasscode = true } label: {
                        row("Change passcode", symbol: "key.fill", tint: passcode.isEnabled ? Theme.gold : Theme.secondary,
                            dimmed: !passcode.isEnabled)
                    }
                    .disabled(!passcode.isEnabled)
                }
                Section {
                    Toggle(isOn: $reminderOn) { label("Daily check-in", symbol: "bell.fill", tint: Theme.Tint.skyInk) }
                        .tint(Theme.success)
                    if reminders.isActive {
                        Picker("Time", selection: $hour) {
                            ForEach(6..<24, id: \.self) { hour in
                                Text(DayMath.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: .now)?
                                    .formatted(date: .omitted, time: .shortened) ?? "\(hour):00").tag(hour)
                            }
                        }
                    }
                    if reminders.access == .denied {
                        Button("Open iOS Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    if reminders.access == .denied {
                        Text("Notifications are off for \(AppConfig.name). Turn them on in iOS Settings to get reminders.")
                    } else if let trial = reminders.trialReminder {
                        Text("Trial reminder set for \(trial.formatted(.dateTime.month(.wide).day())).")
                    }
                }
                Section {
                    Button { requestsFeature = true } label: { row("Request a new feature", symbol: "lightbulb.fill", tint: Theme.gold) }
                    Button { requestReview() } label: { row("Rate \(AppConfig.name)", symbol: "star.fill", tint: Theme.gold) }
                    Button { mail(subject: "\(AppConfig.name) support") } label: {
                        row("Contact support", symbol: "envelope.fill", tint: Theme.gold)
                    }
                } header: {
                    Text("Feedback")
                } footer: {
                    Text("Tell us what would make \(AppConfig.name) better")
                }
                Section("Social") {
                    ShareLink(item: "I've been using \(AppConfig.name) to check in with myself. Give it a try.") {
                        row("Share with friends", symbol: "arrowshape.turn.up.right.fill", tint: Theme.plum)
                    }
                }
                Section("About") {
                    Link(destination: AppConfig.termsURL) { row("Terms of Use", symbol: "doc.text.fill", tint: Theme.secondary) }
                    Link(destination: AppConfig.privacyURL) { row("Privacy Policy", symbol: "hand.raised.fill", tint: Theme.secondary) }
                    HStack {
                        label("Version", symbol: "info.circle.fill", tint: Theme.secondary)
                        Spacer()
                        Text("\(AppConfig.version) (\(AppConfig.build))").foregroundStyle(Theme.secondary)
                    }
                }
                Section {
                    Button("Delete all data", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Everything stays on this device. Deleting removes your entries, routine, results, photo and passcode.")
                }
                #if DEBUG
                Section("Development") {
                    Button("Load sample data") {
                        SampleData.load(into: context, model: model)
                        toasts.show("Sample data loaded")
                    }
                    Button("Reset to first launch", role: .destructive) {
                        model.turnOver {
                            store.resetMock()
                            DataReset.eraseEverything(context: context, model: model, profile: profile, feelings: feelings,
                                                      passcode: passcode, reminders: reminders)
                        }
                    }
                }
                #endif
            }
            .listRowBackground(Theme.card)
        }
        .tint(Theme.ink)
        .scrollContentBackground(.hidden)
        .paperBackground()
        .navigationTitle("Settings")
        .toolbarVisibility(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: sync)
        .task { await reminders.refreshAccess() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await reminders.refreshAccess() } }
        }
        .onChange(of: reminders.isActive) { sync() }
        .onChange(of: passcode.isEnabled) { sync() }
        .onChange(of: passcodeOn) { _, on in setPasscode(on) }
        .onChange(of: reminderOn) { _, on in setReminder(on) }
        .onChange(of: hour) { _, hour in
            guard hour != reminders.hour else { return }
            Task { _ = await reminders.setHour(hour) }
        }
        .sheet(isPresented: $editsProfile) { ProfileEditView().toastHost() }
        .sheet(isPresented: $picksTheme) { ThemeSheet() }
        .sheet(isPresented: $setsPasscode, onDismiss: sync) { PasscodeSetupView().toastHost() }
        .sheet(isPresented: $requestsFeature) { FeatureRequestSheet() }
        .centeredDialog(isPresented: $confirmsDelete, title: "Are you sure?",
                        message: "All your data will be lost permanently",
                        actions: [DialogAction(title: "Go Back", role: .cancel),
                                  DialogAction(title: "Delete", role: .destructive) {
                                      model.turnOver {
                                          DataReset.eraseEverything(context: context, model: model, profile: profile,
                                                                    feelings: feelings, passcode: passcode, reminders: reminders)
                                      }
                                  }])
        .noticeAlert($notice)
    }

    /// A coloured glyph and a title, as every settings row leads.
    private func label(_ title: String, symbol: String, tint: Color, dimmed: Bool = false) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.system(.subheadline, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Spacing.xl)
            Text(title)
                .foregroundStyle(dimmed ? Theme.secondary : Theme.ink)
        }
    }

    private func row(_ title: String, symbol: String, tint: Color, chevron: Bool = true, dimmed: Bool = false) -> some View {
        HStack {
            label(title, symbol: symbol, tint: tint, dimmed: dimmed)
            Spacer()
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(.footnote, weight: .semibold))
                    .foregroundStyle(dimmed ? Theme.secondary.opacity(0.5) : Theme.accent)
            }
        }
        .contentShape(.rect)
    }

    private func mail(subject: String) {
        guard let url = MailLink.make(subject: subject) else { return }
        openURL(url) { accepted in if !accepted { notice = MailLink.unavailable } }
    }

    private func sync() {
        passcodeOn = passcode.isEnabled
        reminderOn = reminders.isActive
        hour = reminders.hour
    }

    private func setPasscode(_ on: Bool) {
        guard on != passcode.isEnabled else { return }
        if on {
            setsPasscode = true
        } else {
            passcode.remove()
            toasts.show("Passcode off")
        }
    }

    private func setReminder(_ on: Bool) {
        guard on != reminders.isActive else { return }
        Task {
            if on {
                let allowed = await reminders.requestAccess()
                let scheduled = allowed ? await reminders.turnOn(hour: hour) : false
                if !scheduled {
                    notice = Notice(title: "Notifications are off",
                                    message: "Turn on notifications for \(AppConfig.name) in iOS Settings to get reminders.")
                }
            } else {
                await reminders.disable()
            }
            sync()
        }
    }
}
