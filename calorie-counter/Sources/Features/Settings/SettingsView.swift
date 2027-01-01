import SwiftData
import SwiftUI

/// Plan, mealtimes, look, Premium, help and data, each group on its own card.
struct SettingsView: View {
    let latestWeight: Double?
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var permission = NotificationPermission.notAsked
    @State private var notice: Notice?
    @State private var lock: PremiumLock?
    @State private var asksDelete = false

    var body: some View {
        @Bindable var model = model
        SheetPage(title: "Settings") {
            group("Plan") {
                SettingsRow(title: "Change my answers", symbol: "slider.horizontal.3") {
                    dismiss()
                    model.changeAnswers(weightKg: latestWeight)
                }
                RowLine()
                HStack {
                    Label("Weight in", systemImage: "scalemass.fill").labelStyle(SettingsLabel()).accessibilityHidden(true)
                    Spacer()
                    Picker("Weight in", selection: $model.usesPounds) {
                        Text("kg").tag(false)
                        Text("lb").tag(true)
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .frame(width: 120)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 56)
            }
            group("Mealtimes") {
                MealtimeRows(reminders: $model.reminders)
                if model.reminders.isOn, permission != .granted {
                    RowLine()
                    SettingsRow(title: permission == .needsSettings ? "Messages are off in iOS. Open Settings" : "Allow messages", symbol: "bell.badge.fill", action: allow)
                }
            }
            group("Look") {
                Picker("Look", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(Theme.Spacing.md)
            }
            group("Premium") {
                if model.entitled {
                    SettingsRow(title: "Manage my plan", symbol: "star.fill") { openURL(URL(string: "https://apps.apple.com/account/subscriptions") ?? AppConfig.termsURL) }
                } else {
                    SettingsRow(title: "See Premium", symbol: "star.fill") { lock = .general }
                }
                RowLine()
                SettingsRow(title: store.isRestoring ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise") { Task { notice = await store.restore() } }
                    .disabled(store.isWorking)
            }
            group("Help") {
                SettingsRow(title: "Write to us", symbol: "envelope.fill") { openURL(AppConfig.contactURL) }
                RowLine()
                SettingsRow(title: "Terms of use", symbol: "doc.text.fill") { openURL(AppConfig.termsURL) }
                RowLine()
                SettingsRow(title: "Privacy policy", symbol: "hand.raised.fill") { openURL(AppConfig.privacyURL) }
            }
            group("Your data") {
                SettingsRow(title: "Delete everything", symbol: "trash.fill", ink: Theme.alert) { asksDelete = true }
                #if DEBUG
                RowLine()
                SettingsRow(title: "Load sample data (debug)", symbol: "wand.and.stars") { try? SampleData.load(into: context, today: model.today) }
                RowLine()
                SettingsRow(title: "End the test plan (debug)", symbol: "star.slash.fill") {
                    store.resetMock()
                    model.entitled = false
                }
                #endif
            }
            Text("Everything you log stays on this iPhone. \(AppConfig.name) \(AppConfig.version) (\(AppConfig.build)). The app counts; it does not give medical advice.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
        }
        // A sheet keeps its last look when it is told "no preference", so System passes on what it is now.
        .preferredColorScheme(model.appearance.colorScheme ?? systemScheme)
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: model.reminders.isOn) { _, isOn in if isOn, permission == .notAsked { allow() } }
        .noticeAlert($notice)
        .paywall($lock)
        .confirmationDialog("Delete everything?", isPresented: $asksDelete, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive, action: deleteAll)
        } message: {
            Text("Your foods, weights, answers, mealtimes and settings are removed from this iPhone. This can't be undone. A subscription goes on until you cancel it in the App Store.")
        }
    }

    private var systemScheme: ColorScheme? {
        UITraitCollection.current.userInterfaceStyle == .dark ? .dark : .light
    }

    private func group(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title).font(Theme.Typeface.calloutStrong).foregroundStyle(Theme.body).padding(.leading, Theme.Spacing.xs).accessibilityAddTraits(.isHeader)
            VStack(spacing: 0, content: rows).card(padding: 0)
        }
    }

    private func allow() {
        Task {
            if permission == .needsSettings {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } else {
                permission = await Reminders.requestPermission()
                if permission == .denied { permission = .needsSettings }
            }
        }
    }

    private func deleteAll() {
        try? SampleData.deleteAll(in: context)
        Reminders.cancelAll()
        dismiss()
        model.deleteEverything()
    }
}
