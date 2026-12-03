import StoreKit
import SwiftData
import SwiftUI

/// Profile, opened from the avatar: Dozy and the sleep goal, the night settings and clearing data
/// first, then the rows every template keeps: Theme, Status, Restore, Manage subscription, Terms, Privacy, Rate,
/// Contact, Version. Rows sit on the page between hairlines, in the app's own type, not a
/// grouped system form.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Mixer.self) private var mixer
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dismiss) private var dismiss
    @State private var showsManage = false
    @State private var showsTimer = false
    @State private var notice: Notice?
    @State private var confirmsClear = false
    @State private var confirmsReset = false
    /// Counts finished clears, so the warning tap plays once per clear.
    @State private var clears = 0

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                HStack(spacing: Theme.Spacing.md) {
                    Image(decorative: "dozy-rested")
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.xs)
                        .frame(width: 72, height: 72)
                        .background(Theme.tile, in: .circle)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        ScreenTitle(title: "Profile")
                        Text(model.entitled ? "\(AppConfig.name) Premium" : "Free sounds")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }

                SettingsSection(title: "Nights") {
                    Button(action: cycleGoal) {
                        SettingsLine(title: "Sleep goal", detail: "Tap to change by half an hour", systemImage: "bed.double", value: NightFormat.goal(model.goalMinutes))
                    }
                    .sensoryFeedback(.selection, trigger: model.goalMinutes)
                    Button(action: { showsTimer = true }) {
                        SettingsLine(title: "Default sleep timer", detail: "What every new mix starts with", systemImage: "timer", value: NightFormat.timer(model.timerMinutes))
                    }
                    Button(action: model.cycleFade) {
                        SettingsLine(title: "Fade-out", detail: "How gently the mix goes quiet", systemImage: "speaker.wave.1", value: NightFormat.fade(model.fadeSeconds))
                    }
                    .sensoryFeedback(.selection, trigger: model.fadeSeconds)
                    Button(action: { confirmsClear = true }) {
                        SettingsLine(title: "Clear saved mixes and nights", systemImage: "trash", tone: Theme.danger)
                    }
                    .confirmationDialog("Clear saved mixes and nights?", isPresented: $confirmsClear, titleVisibility: .visible) {
                        Button("Clear", role: .destructive, action: clearData)
                    } message: {
                        Text("The sound library stays. This cannot be undone.")
                    }
                }

                SettingsSection(title: "Appearance") {
                    SettingsLine(title: "Theme", systemImage: "circle.lefthalf.filled", combinesForAccessibility: false) {
                        Picker("Theme", selection: $model.appearance) {
                            ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        .tint(Theme.accent)
                        // The rows' press style is for whole-row buttons; the menu keeps the system's.
                        .buttonStyle(.automatic)
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                }

                SettingsSection(title: "Subscription") {
                    SettingsLine(title: "Status", systemImage: "checkmark.seal", value: model.entitled ? "Active" : "Not subscribed")
                    Button(action: restore) {
                        SettingsLine(title: store.isWorking ? "Restoring…" : "Restore purchases", systemImage: "arrow.clockwise")
                    }
                    .disabled(store.isWorking)
                    .opacity(store.isWorking ? Theme.disabledOpacity : 1)
                    Button(action: { showsManage = true }) {
                        SettingsLine(title: "Manage subscription", systemImage: "creditcard") { OutboundMark() }
                    }
                }

                SettingsSection(title: "About") {
                    Button(action: { openURL(AppConfig.termsURL) }) {
                        SettingsLine(title: "Terms of use", systemImage: "doc.text") { OutboundMark() }
                    }
                    Button(action: { openURL(AppConfig.privacyURL) }) {
                        SettingsLine(title: "Privacy policy", systemImage: "hand.raised") { OutboundMark() }
                    }
                    Button(action: { requestReview() }) {
                        SettingsLine(title: "Rate the app", systemImage: "star")
                    }
                    Button(action: { openURL(contactURL) }) {
                        SettingsLine(title: "Contact us", systemImage: "envelope") { OutboundMark() }
                    }
                    SettingsLine(title: "Version", systemImage: "info.circle", value: "\(AppConfig.version) (\(AppConfig.build))")
                }

                #if DEBUG
                SettingsSection(title: "Development") {
                    Button(action: loadSampleData) {
                        SettingsLine(title: "Load sample data", systemImage: "tray.and.arrow.down")
                    }
                    Button(action: { confirmsReset = true }) {
                        SettingsLine(title: "Reset app", systemImage: "arrow.counterclockwise", tone: Theme.danger)
                    }
                    .confirmationDialog("Reset app?", isPresented: $confirmsReset, titleVisibility: .visible) {
                        Button("Reset", role: .destructive, action: resetApp)
                    } message: {
                        Text("Clears onboarding and the mock subscription. Saved mixes and nights stay.")
                    }
                }
                #endif
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.section)
        }
        .scrollEdgeEffectStyle(.hard, for: .top)
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer()
                Button("Done") { dismiss() }
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .buttonStyle(PressStyle())
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.background)
        }
        .sensoryFeedback(.warning, trigger: clears)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sheet(isPresented: $showsTimer) {
            DurationSheet(target: .standard, initialMinutes: model.timerMinutes)
        }
    }

    /// 6 h to 10 h in half hours, then round again.
    private func cycleGoal() {
        model.goalMinutes = model.goalMinutes >= 600 ? 360 : model.goalMinutes + 30
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private var contactURL: URL {
        let subject = "\(AppConfig.name) feedback".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "mailto:\(AppConfig.supportEmail)?subject=\(subject)") ?? AppConfig.termsURL
    }

    private func clearData() {
        do {
            try context.delete(model: SavedMix.self)
            try context.delete(model: NightSession.self)
            try context.save()
            clears += 1
        } catch {
            notice = Notice(title: "Could not clear", message: "Your saved mixes and nights are still there. Try again.")
        }
    }

    #if DEBUG
    private func loadSampleData() {
        do {
            try SampleData.load(into: context)
            model.favorites.formUnion(SampleData.favorites)
            notice = Notice(title: "Sample data loaded", message: "Three saved mixes, ten nights and four favorites are in.")
        } catch {
            notice = Notice(title: "Could not load sample data", message: error.localizedDescription)
        }
    }

    private func resetApp() {
        mixer.clear()
        mixer.forgetSeed()
        store.resetMock()
        model.reset()
    }
    #endif
}
