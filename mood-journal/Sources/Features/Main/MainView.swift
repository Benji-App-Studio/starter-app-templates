import SwiftData
import SwiftUI

/// The five tabs, plus what any tab can raise: the paywall, the streak screen and the trial
/// reminder question after a purchase.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(ReminderStore.self) private var reminders
    @Environment(\.modelContext) private var context
    /// False behind the paywall and under the tide: nothing may open by itself then.
    let isShown: Bool
    @State private var asksTrialReminder = false
    @State private var trialReminderSet = false
    @State private var notice: Notice?

    private var showsStreak: Bool { model.presentsStreak && model.openCovers == 0 }

    var body: some View {
        @Bindable var model = model
        ZStack {
            TabView(selection: $model.tab) {
                Tab(AppTab.home.title, systemImage: AppTab.home.symbol, value: AppTab.home) { HomeView() }
                Tab(AppTab.journal.title, systemImage: AppTab.journal.symbol, value: AppTab.journal) { JournalView() }
                Tab(AppTab.tests.title, systemImage: AppTab.tests.symbol, value: AppTab.tests) { TestsView() }
                Tab(AppTab.growth.title, systemImage: AppTab.growth.symbol, value: AppTab.growth) { GrowthView() }
                Tab(AppTab.profile.title, systemImage: AppTab.profile.symbol, value: AppTab.profile) { ProfileView() }
            }
            .tint(Theme.plum)
            if showsStreak {
                StreakView { model.presentsStreak = false }
                    .transition(IrisTransition(origin: Theme.Size.streakPill))
                    .zIndex(1)
            }
        }
        .animation(Motion.celebrate, value: showsStreak)
        .sensoryFeedback(.selection, trigger: model.tab)
        .sheet(isPresented: $model.presentsPaywall) {
            PaywallView { model.presentsPaywall = false }
                .toastHost()
        }
        .dialogCover(isPresented: $asksTrialReminder) { close in
            RingDialog(symbol: "bell.fill", ring: [Theme.plum, Theme.Tint.roseInk, Theme.Tint.skyInk],
                       title: ReminderConfig.trialPromptTitle, message: ReminderConfig.trialPromptBody,
                       primary: "Remind Me", secondary: "No, thanks",
                       onPrimary: { close(); remindTrial() },
                       onSecondary: { close(); model.trialReminderAsked = true })
        }
        .dialogCover(isPresented: $trialReminderSet) { close in
            RingDialog(symbol: "checkmark", ring: [Theme.success, Theme.Tint.sageInk.opacity(0.6)],
                       title: ReminderConfig.trialEnabledTitle, message: ReminderConfig.trialEnabledBody,
                       primary: "Ok", onPrimary: close)
        }
        .noticeAlert($notice)
        .task {
            addStarters()
            checkTrialQuestion()
        }
        .onChange(of: isShown) { checkTrialQuestion() }
        .onChange(of: model.entitled) { checkTrialQuestion() }
        .onChange(of: model.presentsPaywall) { checkTrialQuestion() }
    }

    /// A first routine so Home never opens empty.
    private func addStarters() {
        guard !model.startersAdded else { return }
        for pick in RoutineConfig.starters {
            context.insert(RoutineTask(title: pick.title, category: pick.category, action: pick.action, symbol: pick.symbol))
        }
        context.insert(InboxItem(title: "Welcome, \(model.displayName)",
                                 body: "Your routine is ready on Home. Start with how today feels.", symbol: "sparkles"))
        model.startersAdded = true
    }

    private func checkTrialQuestion() {
        guard isShown, model.entitled, model.trialStartedAt != nil, !model.trialReminderAsked, !model.presentsPaywall else { return }
        asksTrialReminder = true
        model.trialReminderAsked = true
    }

    private func remindTrial() {
        model.trialReminderAsked = true
        Task {
            let date = ReminderStore.trialReminderDate(trialDays: TrialInfo.days(store), from: model.trialStartedAt ?? .now)
            guard await reminders.requestAccess(), await reminders.scheduleTrialReminder(on: date) else {
                notice = Notice(title: "Notifications are off",
                                message: "Turn on notifications for \(AppConfig.name) in iOS Settings to get the trial reminder.")
                return
            }
            context.insert(InboxItem(title: "Trial reminder set",
                                     body: "We'll remind you on \(date.formatted(.dateTime.month(.wide).day())).", symbol: "bell.fill"))
            try? await Task.sleep(for: .milliseconds(450))
            trialReminderSet = true
        }
    }
}
