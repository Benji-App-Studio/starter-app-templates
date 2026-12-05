import SwiftUI

/// Alerts on this device, and which alerts a new task starts with.
struct NotificationSettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var permission: NotificationPermission?
    @State private var showsPrompt = false

    var body: some View {
        @Bindable var model = model
        List {
            Section {
                Toggle(isOn: $model.alertsEnabled) {
                    SettingsLabel(title: "Alerts on this iPhone", symbol: "bell.badge.fill", color: .coral)
                }
            } footer: {
                if permission == .needsSettings {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Notifications are off for \(AppConfig.name) in iOS Settings, so alerts can't reach you.")
                        Button("Open iOS Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .font(Theme.Typeface.caption.weight(.semibold))
                    }
                } else if permission == .notAsked && model.alertsEnabled {
                    Button("Allow notifications") { showsPrompt = true }
                        .font(Theme.Typeface.caption.weight(.semibold))
                }
            }
            Section {
                ForEach(TaskAlert.defaults) { alert in
                    let on = model.defaultAlerts.contains(alert)
                    Button {
                        if on { model.defaultAlerts.removeAll { $0 == alert } } else { model.defaultAlerts.append(alert) }
                    } label: {
                        HStack {
                            Text(alert.title).foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                                .opacity(on ? 1 : 0)
                        }
                        .contentShape(.rect)
                    }
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            } header: {
                Text("Default alerts")
            } footer: {
                Text("New tasks start with these. Change them per task in the task sheet.")
            }
            .disabled(!model.alertsEnabled)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Notifications & Alerts")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: model.defaultAlerts)
        .sensoryFeedback(.selection, trigger: model.alertsEnabled)
        .sheet(isPresented: $showsPrompt, onDismiss: { Task { await read() } }) {
            NotificationPrompt()
        }
        .task { await read() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await read() } }
        }
    }

    private func read() async {
        permission = await Reminders.currentPermission()
    }
}
