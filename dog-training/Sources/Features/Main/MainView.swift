import SwiftData
import SwiftUI

/// The app: four tabs, My plan, Explore, Wellbeing and Walks. The dog's profile opens from the avatar on
/// every tab; a paywall opened from inside the app is a sheet.
struct MainView: View {
    @Environment(AppModel.self) private var model
    @Environment(WalkTracker.self) private var tracker
    @Environment(\.modelContext) private var context
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @Query private var events: [CareEvent]

    private var reminders: ReminderPlan {
        ReminderPlan(training: model.reminder, dogName: model.dog.name, events: events.compactMap(EventNotice.init))
    }

    var body: some View {
        @Bindable var model = model
        TabStrip()
            .paywallSheet(isOnTop: !model.showsProfile)
            .fullScreenCover(isPresented: $model.showsProfile) {
                ProfileView()
                    .appColorScheme(presenterScheme: colorScheme)
            }
            .task {
                seedKnownCommands()
                saveInterruptedWalk()
            }
            .onChange(of: reminders, initial: true) { _, plan in Reminders.apply(plan) }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Reminders.apply(reminders) }
            }
    }

    /// iOS ended the app during a walk: what was recorded goes to the list.
    private func saveInterruptedWalk() {
        guard !tracker.isTracking, let draft = WalkDraft.take() else { return }
        context.insert(Walk(name: WalkFormat.name(for: draft.startedAt), startedAt: draft.startedAt,
                            seconds: Int(draft.savedAt.timeIntervalSince(draft.startedAt)), meters: draft.meters, route: draft.route))
        try? context.save()
    }

    /// Commands picked in onboarding start as mastered, once. After that the person decides: a command
    /// they take off the list stays off.
    private func seedKnownCommands() {
        guard !model.knownCommandsSeeded else { return }
        model.knownCommandsSeeded = true
        let known = model.dog.knownCommands
        let have = Set(((try? context.fetch(FetchDescriptor<MasteredCommand>())) ?? []).map(\.commandID))
        // An app updated from a version without this note has them already.
        guard have.isDisjoint(with: known) else { return }
        for id in known.sorted() { context.insert(MasteredCommand(commandID: id)) }
    }
}
