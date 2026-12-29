import StoreKit
import SwiftData
import SwiftUI
import UIKit

/// Settings as separate cream boards stacked over the dimmed room, the close button under them: sound, focus (keep baking, strict focus, alerts), the screen,
/// Pro (status, restore, manage), about (terms, privacy, rate, contact, credits, version), Delete
/// all data, and in debug builds sample data and Reset app.
struct SettingsCard: View {
    @Environment(AppModel.self) private var model
    @Environment(RoomStore.self) private var room
    @Environment(PurchaseStore.self) private var store
    @Environment(FocusTimer.self) private var timer
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.scenePhase) private var scenePhase
    let onSounds: () -> Void
    let onProRequired: () -> Void
    let onCredits: () -> Void
    let onToast: (String) -> Void
    let onClose: () -> Void
    @State private var permission: AlertPermission?
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var confirmsDelete = false
    @State private var confirmsReset = false
    #if DEBUG
    @AppStorage(Economy.fastOvenKey) private var fastOven = false
    #endif

    var body: some View {
        @Bindable var room = room
        VStack(spacing: Theme.Spacing.md) {
            // No card: each section is its own board floating over the room, like a pinned menu.
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    SettingsSection(title: "SOUND") {
                        SettingsSwitch(title: "SOUND EFFECTS", isOn: $room.state.sounds)
                        SettingsLink(title: "BACKGROUND SOUND", value: room.state.ambience.title, action: onSounds)
                    }

                    SettingsSection(title: "FOCUS", note: alertsNote) {
                        SettingsSwitch(title: "KEEP BAKING PAST THE END", isOn: $room.state.keepBaking)
                        SettingsSwitch(title: "STRICT FOCUS", isOn: $room.state.strict)
                        SettingsSwitch(title: "DING WHEN THE OVEN'S DONE", isOn: $room.state.alerts)
                    }

                    SettingsSection(title: "SCREEN", note: "KEEPS THE SCREEN AWAKE WHILE A TIMER RUNS. USES MORE BATTERY.") {
                        SettingsSwitch(title: "SCREEN ALWAYS ON", isOn: $room.state.screenAlwaysOn)
                    }

                    SettingsSection(title: "PRO") {
                        SettingsLink(title: "STATUS", value: model.entitled ? "ACTIVE" : "NOT YET")
                        SettingsLink(title: store.isWorking ? "RESTORING..." : "RESTORE PURCHASES", action: restore)
                            .disabled(store.isWorking)
                        SettingsLink(title: "MANAGE SUBSCRIPTION") { showsManage = true }
                    }

                    SettingsSection(title: "ABOUT") {
                        SettingsLink(title: "TERMS OF USE", symbol: "arrow.up.right") { openURL(AppConfig.termsURL) }
                        SettingsLink(title: "PRIVACY POLICY", symbol: "arrow.up.right") { openURL(AppConfig.privacyURL) }
                        SettingsLink(title: "RATE THE APP") { requestReview() }
                        SettingsLink(title: "CONTACT US", symbol: "arrow.up.right") { openURL(contactURL) }
                        SettingsLink(title: "CREDITS", action: onCredits)
                        SettingsLink(title: "VERSION", value: "\(AppConfig.version) (\(AppConfig.build))")
                    }

                    SettingsSection(title: "DATA") {
                        SettingsLink(title: "DELETE ALL DATA", tint: Theme.coral) { confirmsDelete = true }
                    }

                    #if DEBUG
                    SettingsSection(title: "DEVELOPMENT") {
                        SettingsLink(title: "LOAD SAMPLE DATA", action: loadSampleData)
                        SettingsSwitch(title: "FAST OVEN (1 MIN = 1 SEC)", isOn: $fastOven)
                        SettingsLink(title: "RESET APP", tint: Theme.coral) { confirmsReset = true }
                    }
                    #endif
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xl)
                .frame(maxWidth: Theme.Size.cardMaxWidth + Theme.Spacing.gutter * 2)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            // Boards scrolled past the edges fade out rather than slide under the status bar.
            .mask {
                // A fixed fade band at each edge; the boards are padded by the same amount, so at
                // rest nothing sits inside the fade.
                VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: Theme.Spacing.xl)
                    Color.black
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: Theme.Spacing.xl)
                }
            }
            CloseButton(action: onClose)
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .confirmationDialog("Delete all data?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: deleteAll)
        } message: {
            Text("Your treats, furniture, rooms, looks, tags and every baked session are removed. Pro stays. This cannot be undone.")
        }
        .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
            Button("Reset", role: .destructive, action: resetApp)
        } message: {
            Text("Back to the first launch: the story, an empty room, an empty book and no mock subscription.")
        }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
        .sensoryFeedback(.warning, trigger: confirmsReset) { _, new in new }
        .onChange(of: room.state.strict) { _, on in
            guard on, !model.entitled else { return }
            room.state.strict = false
            onProRequired()
        }
        .onChange(of: room.state.alerts) { _, on in
            if on { Task { await confirmAlerts() } }
        }
        .task(id: scenePhase) {
            if scenePhase == .active { await recheckAlerts() }
        }
    }

    private var alertsNote: String {
        permission == .needsSettings
            ? "NOTIFICATIONS ARE OFF FOR \(AppConfig.name.uppercased()) IN IOS SETTINGS. TURN THEM ON THERE TO HEAR THE DING."
            : "THE DING ALSO GIVES A HEADS-UP \(Economy.headsUp) MINUTES BEFORE. STRICT FOCUS: LEAVE THE APP DURING A SESSION AND THE BATCH BURNS. LOCKING THE SCREEN IS FINE."
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    /// The switch only stays on with permission. iOS asks if it still can; otherwise the note
    /// points to iOS Settings and the switch goes back off.
    private func confirmAlerts() async {
        let result = await SessionAlerts.requestPermission()
        permission = result
        if result != .granted {
            room.state.alerts = false
            if result == .needsSettings, let url = URL(string: UIApplication.openSettingsURLString) {
                openURL(url)
            }
        }
    }

    /// Permission can be revoked in iOS Settings; show the switch off in that case.
    private func recheckAlerts() async {
        let current = await SessionAlerts.currentPermission()
        permission = current
        if room.state.alerts, current != .granted {
            room.state.alerts = false
        }
    }

    private func deleteAll() {
        timer.reset()
        room.reset()
        do {
            try context.delete(model: FocusSession.self)
            try context.save()
            onToast("ALL CLEAN. A FRESH START!")
        } catch {
            context.rollback()
            notice = Notice(title: "Not deleted", message: "Your iPhone could not remove the sessions. Try again in a moment.")
        }
        onClose()
    }

    private func loadSampleData() {
        SampleData.load(into: context, room: room)
        onToast("SAMPLE BAKERY LOADED!")
        onClose()
    }

    private func resetApp() {
        try? context.delete(model: FocusSession.self)
        try? context.save()
        timer.reset()
        room.reset()
        store.resetMock()
        model.reset()
    }
}
