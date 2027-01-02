import StoreKit
import SwiftData
import SwiftUI

/// Everything that can be set, in rounded groups on one page.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    /// The column of signs grows with the text.
    @ScaledMetric(relativeTo: .body) private var signWidth = 26.0
    @State private var showsManage = false
    @State private var notice: Notice?
    @State private var asksDelete = false
    @State private var asksReset = false

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                pro
                group("My day") {
                    DatePicker("I get up", selection: end(.rise), displayedComponents: .hourAndMinute)
                    Divider()
                    DatePicker("I go to bed", selection: end(.windDown), displayedComponents: .hourAndMinute)
                    Divider()
                    Stepper(value: $model.dayLimit, in: 60...900, step: 30) {
                        HStack {
                            Text("A good day holds")
                            Spacer(minLength: Theme.Spacing.xs)
                            Text(DurationText.long(model.dayLimit)).foregroundStyle(Theme.secondary).monospacedDigit()
                        }
                    }
                    Divider()
                    LabeledContent("The week starts on") {
                        Picker("The week starts on", selection: $model.firstWeekday) {
                            ForEach([1, 2, 7], id: \.self) { Text(Calendar.current.weekdaySymbols[$0 - 1]).tag($0) }
                        }
                        .fixedSize()
                    }
                }
                alerts
                group("Look") {
                    Picker("Look", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Divider()
                    Text("Color of the app").frame(maxWidth: .infinity, alignment: .leading)
                    ColorDots(selection: $model.themeColor)
                }
                group("Purchases") {
                    row(store.isWorking ? "Looking for purchases…" : "Restore purchases", "arrow.clockwise") { Task { notice = await store.restore() } }
                        .disabled(store.isWorking)
                    Divider()
                    row("Manage subscription", "creditcard") { showsManage = true }
                }
                group("About") {
                    row("Write to us", "envelope") { if let url = AppConfig.contactURL { openURL(url) } }
                    Divider()
                    row("Terms of use", "doc.text") { openURL(AppConfig.termsURL) }
                    Divider()
                    row("Privacy", "hand.raised") { openURL(AppConfig.privacyURL) }
                    Divider()
                    LabeledContent("Version", value: "\(AppConfig.version) (\(AppConfig.build))")
                        .frame(minHeight: Theme.Size.target)
                }
                group("Data") {
                    Text("Your plan is only on this iPhone.")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Divider()
                    row("Delete everything", "trash", color: Theme.danger) { asksDelete = true }
                    #if DEBUG
                    Divider()
                    row("Start over (test builds only)", "arrow.counterclockwise", color: Theme.danger) { asksReset = true }
                    #endif
                }
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Text("Settings").font(Theme.Typeface.title2).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                Spacer()
                SheetCloseButton { dismiss() }
            }
            .padding(.leading, Theme.Spacing.gutter)
            .padding(.trailing, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.md)
            .background(Theme.background)
        }
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .tint(model.tint)
        .preferredColorScheme(model.appearance.colorScheme)
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
        .sheet(item: $model.paywall) { reason in
            PaywallView(reason: reason, isSheet: true) { model.paywall = nil }
        }
        .confirmationDialog("Delete everything?", isPresented: $asksDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                model.opened = nil
                TaskActions.deleteAll(context: context)
                dismiss()
            }
        } message: {
            Text("The line, the basket and the shelf are emptied. This cannot be undone.")
        }
        .confirmationDialog("Start over?", isPresented: $asksReset, titleVisibility: .visible) {
            Button("Start over", role: .destructive) {
                TaskActions.deleteAll(andEnds: true, context: context)
                Reminders.cancelTrialReminder()
                store.resetMock()
                dismiss()
                model.reset()
            }
        } message: {
            Text("Everything is deleted and the first page comes back.")
        }
    }

    // MARK: Groups

    @ViewBuilder
    private var pro: some View {
        if model.entitled {
            Label("\(AppConfig.name) Pro is open", systemImage: "checkmark.seal.fill")
                .font(Theme.Typeface.headline)
                .card()
        } else {
            Button { model.showPlans(.settings) } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(AppConfig.name) Pro").font(Theme.Typeface.headline)
                        Text("Repeats, your own alerts, all signs").font(Theme.Typeface.subheadline)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Theme.onAccent)
                .multilineTextAlignment(.leading)
                .padding(Theme.Spacing.md)
                .background(.tint, in: .rect(cornerRadius: Theme.Radius.card))
            }
            .buttonStyle(PressStyle(scale: 0.98))
        }
    }

    private var alerts: some View {
        @Bindable var model = model
        return group("Alerts") {
            AlertPermission(isOn: model.alertsEnabled) {
                Toggle("Remind me", isOn: $model.alertsEnabled)
            }
            if model.alertsEnabled {
                Divider()
                Text("A new thing reminds me").frame(maxWidth: .infinity, alignment: .leading)
                FlowLayout {
                    ForEach(TaskAlert.defaults) { alert in
                        ChoiceChip(title: alert.title, isSelected: model.defaultAlerts.contains(alert), color: model.tint) {
                            if let index = model.defaultAlerts.firstIndex(of: alert) {
                                model.defaultAlerts.remove(at: index)
                            } else {
                                model.defaultAlerts.append(alert)
                            }
                        }
                    }
                }
            }
        }
    }

    private func end(_ anchor: TaskAnchor) -> Binding<Date> {
        Binding(get: { TimeText.date(anchor == .rise ? model.wakeMinute : model.bedMinute) },
                set: { DayEnds.set(anchor, clock: PlanDay.minuteOfDay($0), alerts: nil, model: model, context: context) })
    }

    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.headline)
                .padding(.leading, Theme.Spacing.xxs)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Theme.Spacing.xs, content: content)
                .card()
        }
    }

    private func row(_ title: String, _ symbol: String, color: Color = Theme.ink, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol).frame(width: signWidth)
                Text(title).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .foregroundStyle(color)
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.99))
    }
}
