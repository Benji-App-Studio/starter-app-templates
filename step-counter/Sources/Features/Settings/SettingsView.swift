import StoreKit
import SwiftData
import SwiftUI

/// Profile, units, goals, Health, the reminder, and the rows every template keeps:
/// Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate, Contact, Version, data.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Profile.self) private var profile
    @Environment(ActivitySync.self) private var sync
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @State private var showsManage = false
    @State private var showsGoals = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    @State private var confirmsSample = false

    var body: some View {
        @Bindable var model = model
        @Bindable var profile = profile
        NavigationStack {
            Form {
                Section("Profile") {
                    HStack(spacing: Theme.Spacing.sm) {
                        AvatarView(initial: profile.initial, tint: profile.tint.color)
                        TextField("Your name", text: $profile.name)
                            .textContentType(.givenName)
                            .submitLabel(.done)
                    }
                    TintPicker(selection: $profile.tint)
                        .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: Theme.Spacing.md,
                                                  bottom: Theme.Spacing.xs, trailing: Theme.Spacing.md))
                }

                Section {
                    Picker("Units", selection: $profile.units) {
                        ForEach(UnitSystem.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Units")
                } footer: {
                    Text(profile.units == .metric ? "Kilometers, kilograms and centimeters." : "Miles, pounds, feet and inches.")
                }

                Section("Body") {
                    BodyFields(isCard: false)
                }

                Section("Goals") {
                    Button { showsGoals = true } label: {
                        LabeledContent("Daily goals", value: "\(profile.stepGoal.formatted()) steps")
                    }
                }

                Section("Week starts on") {
                    Picker("Week starts on", selection: $profile.weekStartsMonday) {
                        Text("Monday").tag(true)
                        Text("Sunday").tag(false)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section {
                    Toggle("Read steps from Apple Health", isOn: $profile.healthEnabled)
                        .disabled(!HealthReader.isAvailable)
                } header: {
                    Text("Step source")
                } footer: {
                    Text("Stridely only reads steps, distance and floors. It never writes to Health, and nothing leaves this phone.")
                }

                Section("Reminder") {
                    Toggle("Daily walk reminder", isOn: $profile.reminderOn)
                    if profile.reminderOn {
                        DatePicker("Time", selection: $profile.reminderTime, displayedComponents: .hourAndMinute)
                    }
                }

                Section("Appearance") {
                    AppearancePicker(selection: $model.appearance)
                }

                Section("Subscription") {
                    LabeledContent("Status", value: model.entitled ? "Active" : "Not subscribed")
                    Button {
                        Task { notice = await store.restore() }
                    } label: {
                        Label(store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    Button("Manage subscription", systemImage: "creditcard") { showsManage = true }
                }

                Section("About") {
                    Button("Terms of use", systemImage: "doc.text") { openURL(AppConfig.termsURL) }
                    Button("Privacy policy", systemImage: "hand.raised") { openURL(AppConfig.privacyURL) }
                    Button("Rate the app", systemImage: "star") { requestReview() }
                    Button("Contact us", systemImage: "envelope") { openURL(contactURL) }
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                Section {
                    Button("Delete all data", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                } footer: {
                    Text("Removes counted days, workouts, weights and challenges from this phone. Apple Health is not touched.")
                }

                #if DEBUG
                Section("Development") {
                    Button("Load sample data", systemImage: "wand.and.stars") { confirmsSample = true }
                    Button("Reset app", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmsReset = true
                    }
                }
                #endif
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .tint(Theme.accent)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showsGoals) { GoalsSheet() }
            .manageSubscriptionsSheet(isPresented: $showsManage)
            .noticeAlert($notice)
            .onChange(of: profile.healthEnabled) { _, on in
                guard on else { return }
                Task {
                    profile.healthEnabled = await sync.health.requestAccess()
                    await sync.refresh(context: context, profile: profile)
                }
            }
            .onChange(of: profile.reminderOn) { _, on in
                Task {
                    if on, !(await Reminders.requestPermission()) {
                        profile.reminderOn = false
                        notice = Notice(title: "Notifications are off",
                                        message: "Allow notifications for Stridely in Settings to get the reminder.")
                        return
                    }
                    await Reminders.schedule(on: on, minuteOfDay: profile.reminderMinute)
                }
            }
            .onChange(of: profile.reminderMinute) {
                Task { await Reminders.schedule(on: profile.reminderOn, minuteOfDay: profile.reminderMinute) }
            }
            .sensoryFeedback(.selection, trigger: profile.tint)
            .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
            .sensoryFeedback(.warning, trigger: confirmsReset) { _, new in new }
            .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete everything", role: .destructive) { deleteAll() }
            } message: {
                Text("This can't be undone. You'll start again from onboarding.")
            }
            .confirmationDialog("Load sample data?", isPresented: $confirmsSample, titleVisibility: .visible) {
                Button("Replace with sample data") {
                    SampleData.load(into: context, profile: profile)
                    dismiss()
                }
            } message: {
                Text("Replaces what's stored with 14 months of walks, workouts and weights.")
            }
            .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) { resetApp() }
            } message: {
                Text("Clears onboarding, the profile and the mock subscription. Stored days stay.")
            }
        }
    }

    /// The sheet closes first; the wipe follows once it is gone, so the app returns to onboarding cleanly.
    private func deleteAll() {
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.dismissDelay)
            DataWipe.all(in: context)
            await Reminders.schedule(on: false, minuteOfDay: 0)
            profile.reset()
            model.onboardingDone = false
        }
    }

    private func resetApp() {
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.dismissDelay)
            store.resetMock()
            model.reset()
            profile.reset()
        }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)")!
    }
}
