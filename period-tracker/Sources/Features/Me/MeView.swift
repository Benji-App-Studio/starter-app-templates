import SwiftData
import SwiftUI

/// Settings: the cycle, reminders, the look, units, Pro, help.
struct MeView: View {
    let diary: Diary
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?
    @State private var isDeleting = false

    var body: some View {
        @Bindable var model = model
        Page(title: "Me") {
            RowCard {
                FormRow(title: "The app is for") {
                    Picker("The app is for", selection: $model.goal) { ForEach(Goal.allCases) { Text($0.title).tag($0) } }.rowMenu()
                }
                .font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                RowLine()
                row("drop", "About my cycle", note: cycleNote) { navigator.sheet = .aboutCycle }
                RowLine(inset: 40)
                row("calendar", "Period days", note: diary.book.current.map { "Last one: \($0.start.long)" }) { navigator.sheet = .dates }
            }
            RowCard {
                row("bell", "Reminders", note: reminderNote) { navigator.sheet = .reminders }
                RowLine(inset: 40)
                row("paintpalette", "Look", note: "\(model.homeTheme.title), \(model.appearance.title.lowercased())") { navigator.sheet = .look }
                RowLine()
                FormRow(title: "Units") {
                    Picker("Units", selection: $model.isMetric) { Text("kg, °C").tag(true); Text("lb, °F").tag(false) }.rowMenu()
                }
                .font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
            }
            RowCard {
                if model.entitled {
                    SettingRow(symbol: "checkmark.seal.fill", title: "\(AppConfig.name) Pro is yours", note: "Manage it in the App Store settings.") { EmptyView() }
                } else {
                    row("sparkles", "\(AppConfig.name) Pro", note: "All routines, and the page for your doctor") { navigator.askPrice(.general) }
                }
                RowLine(inset: 40)
                row("arrow.clockwise", "Restore purchases") { Task { notice = await store.restore() } }
            }
            RowCard {
                if let mail = URL(string: "mailto:\(AppConfig.supportEmail)") { row("envelope", "Contact us", opens: "arrow.up.right") { openURL(mail) } }
                RowLine(inset: 40)
                row("doc.text", "Terms of use", opens: "arrow.up.right") { openURL(AppConfig.termsURL) }
                RowLine(inset: 40)
                row("hand.raised", "Privacy", note: "Your days stay on this phone", opens: "arrow.up.right") { openURL(AppConfig.privacyURL) }
            }
            RowCard {
                Button { isDeleting = true } label: { SettingRow(symbol: "trash", title: "Delete everything", note: "Every day, answer and setting", color: Theme.danger) { EmptyView() } }.buttonStyle(SinkStyle())
                #if DEBUG
                RowLine(inset: 40)
                row("wand.and.stars", "Load sample days", note: "Only in test builds") { SampleData.load(into: context); model.runningStart = nil }
                RowLine(inset: 40)
                row("arrow.counterclockwise", "Start over", note: "Only in test builds") { wipe(keepingSubscription: false) }
                #endif
            }
            Text("Version \(AppConfig.version) (\(AppConfig.build))").font(Theme.Typeface.small).foregroundStyle(Theme.secondary).frame(maxWidth: .infinity)
        }
        .tint(Theme.accentInk)
        .noticeAlert($notice)
        .confirmationDialog("Delete everything?", isPresented: $isDeleting, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) { wipe(keepingSubscription: true) }
        } message: { Text("Your days, answers and settings leave this phone. Nobody can bring them back. A subscription goes on; you end it in the App Store.") }
    }

    private func row(_ symbol: String, _ title: String, note: String? = nil, opens: String = "chevron.right", action: @escaping () -> Void) -> some View {
        Button(action: action) { SettingRow(symbol: symbol, title: title, note: note, opens: opens) }.buttonStyle(SinkStyle())
    }

    private var cycleNote: String {
        "\(diary.book.averageCycle.days), period \(diary.book.averagePeriod.days)"
    }

    private var reminderNote: String {
        let on = [model.periodReminder, model.fertileReminder && model.canShowFertile(diary.today), model.dailyLogReminder].filter(\.self).count
        return on == 0 ? "Off" : "\(on) on"
    }

    private func wipe(keepingSubscription: Bool) {
        Reminders.cancelAll()
        if !keepingSubscription { store.resetMock() }
        withAnimation(Motion.slide) { model.reset(keepingSubscription: keepingSubscription) }
        DayLogs.deleteAll(in: context)
    }
}
