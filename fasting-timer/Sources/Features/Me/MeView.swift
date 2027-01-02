import SwiftData
import SwiftUI

/// The length and the times, weight, what is written down, Pro, and the way out.
struct MeView: View {
    let book: FastBook
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(Candle.self) private var candle
    @Environment(PurchaseStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @State private var asksDelete = false
    @State private var isNaming = false
    @State private var name = ""
    @State private var notice: Notice?

    private var profile: Profile { model.profile }

    var body: some View {
        @Bindable var model = model
        Page(title: profile.name.isEmpty ? "Me" : profile.name) {
            RowCard {
                row("flame", "Your candle", value: "\(preferences.plan.fastHours) hours") { navigator.cut(true) }
                RowLine(inset: 40)
                row("bell", "Reminders and times", value: FastFormat.time(preferences.startTime)) { navigator.sheet = .reminders }
                RowLine(inset: 40)
                row("heart", CareConfig.title, note: profile.needsCare ? "12 hours at most" : "Who should not fast for long") { navigator.sheet = .care }
            }
            if profile.keepsWeight { WeightCard() }
            RowCard(title: "Write down") {
                keep("Meals", "meals", profile.keepsMeals)
                RowLine()
                keep("Weight", "weight", profile.keepsWeight)
            }
            RowCard {
                row("person", "Name", value: profile.name.isEmpty ? "Add" : "") { name = profile.name; isNaming = true }
                RowLine(inset: 40)
                row("ruler", "About your body", note: "Height, age and your goal") { navigator.sheet = .body }
                RowLine(inset: 40)
                SettingRow(symbol: "circle.lefthalf.filled", title: "Look") {
                    Picker("Look", selection: $model.appearance) { ForEach(Appearance.allCases) { Text($0.title).tag($0) } }.rowMenu()
                }
            }
            RowCard {
                if model.entitled {
                    SettingRow(symbol: "checkmark.seal", title: "Pro is active", note: "Thank you.") { EmptyView() }
                } else {
                    row("sparkles", "See Pro", note: profile.needsCare ? "All recipes and your whole weight history" : "Long candles, all recipes, your whole weight history") { navigator.askPrice(.general) }
                    RowLine(inset: 40)
                    row("ticket", "I have a code", value: model.redeemedCode ?? "") { navigator.sheet = .code }
                }
                RowLine(inset: 40)
                row("arrow.clockwise", "Restore purchases") { Task { notice = await store.restore() } }
            }
            RowCard {
                row("envelope", "Write to us", opens: "arrow.up.right") { if let url = AppConfig.contactURL { openURL(url) } }
                RowLine(inset: 40)
                row("doc.text", "Terms of use", opens: "arrow.up.right") { openURL(AppConfig.termsURL) }
                RowLine(inset: 40)
                row("hand.raised", "Privacy", opens: "arrow.up.right") { openURL(AppConfig.privacyURL) }
                RowLine(inset: 40)
                Button { asksDelete = true } label: {
                    SettingRow(symbol: "trash", title: "Delete all my data", note: "Fasts, meals, weight, water and answers", color: Theme.danger) { EmptyView() }
                }
                .buttonStyle(SinkStyle())
            }
            #if DEBUG
            RowCard(title: "Only in debug builds") {
                row("square.stack.3d.up", "Load sample data") { SampleData.load(into: context, startHour: preferences.startHour, profile: profile) }
                RowLine(inset: 40)
                row("arrow.uturn.backward", "First start again") { startAgain(keepsPro: false) }
            }
            #endif
            Text("\(AppConfig.name) \(AppConfig.version) (\(AppConfig.build)). \(CareConfig.always) Everything stays on this phone.")
                .font(Theme.Typeface.small).foregroundStyle(Theme.secondary).padding(.horizontal, Theme.Spacing.xs)
        }
        .alert("What is your name?", isPresented: $isNaming) {
            TextField("Name", text: $name)
            Button("Save") { model.setAnswer(String(name.trimmingCharacters(in: .whitespaces).prefix(40)), for: Profile.Key.name) }
            Button("Cancel", role: .cancel) {}
        }
        .confirmationDialog("Delete all your data?", isPresented: $asksDelete, titleVisibility: .visible) {
            Button("Delete everything", role: .destructive) { startAgain(keepsPro: true) }
        } message: {
            Text("All fasts, meals, weights, water and answers go from this phone. This can't be undone. Pro stays with your App Store account.")
        }
        .noticeAlert($notice)
    }

    private func row(_ symbol: String, _ title: String, note: String? = nil, value: String = "", opens: String = "chevron.right", _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if value.isEmpty {
                SettingRow(symbol: symbol, title: title, note: note, opens: opens)
            } else {
                SettingRow(symbol: symbol, title: title, note: note) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(value)
                        Image(systemName: opens).font(.footnote.weight(.semibold))
                    }
                }
            }
        }
        .buttonStyle(SinkStyle())
    }

    private func keep(_ title: String, _ id: String, _ isOn: Bool) -> some View {
        KeepToggle(title: title, isOn: isOn) { new in withAnimation(Motion.arrive) { Keeps.set(id, new, in: model) } }
    }

    private func startAgain(keepsPro: Bool) {
        do {
            try context.delete(model: Fast.self)
            try context.delete(model: MealEntry.self)
            try context.delete(model: WeightEntry.self)
            try context.delete(model: DayLog.self)
            try context.save()
        } catch {
            context.rollback()
            notice = Notice(title: "Not deleted", message: "The phone could not delete your data. Close the app and try again.")
            return
        }
        Reminders.cancelAll()
        preferences.reset()
        if !keepsPro {
            store.resetPractice()
            model.entitled = false
        }
        navigator.reset()
        withAnimation(Motion.arrive) { model.reset() }
    }
}

/// A switch that only reports, because what it stands for is worked out from the answers.
private struct KeepToggle: View {
    let title: String
    let isOn: Bool
    let onChange: (Bool) -> Void
    @State private var shown = false

    var body: some View {
        Toggle(title, isOn: $shown)
            .font(Theme.Typeface.strong)
            .foregroundStyle(Theme.ink)
            .tint(Theme.accent)
            .frame(minHeight: Theme.Size.row)
            .onAppear { shown = isOn }
            .onChange(of: isOn) { shown = isOn }
            .onChange(of: shown) { if shown != isOn { onChange(shown) } }
    }
}
