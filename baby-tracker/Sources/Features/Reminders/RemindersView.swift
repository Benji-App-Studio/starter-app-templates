import SwiftData
import SwiftUI
import UserNotifications

/// The selected baby's reminders, each with an on/off switch, then the two ways to add one:
/// recurring (feed, nap, pump, custom) and one-time.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \Reminder.createdAt) private var reminders: [Reminder]
    @State private var editing: ReminderRoute?
    @State private var choosesType = false
    @State private var chosen: ReminderRoute?
    @State private var permission: UNAuthorizationStatus?
    @Environment(\.scenePhase) private var phase

    private var profileID: UUID {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum).id
    }

    /// Nil on the parent's own page.
    private var baby: Baby? { babies.first { $0.id == profileID } }

    /// Recurring first, then one-time, each in the order they were made.
    private var listed: [Reminder] {
        let mine = reminders.filter { $0.profileID == profileID }
        return mine.filter(\.isRecurring) + mine.filter { !$0.isRecurring }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if permission == .denied {
                    notificationsOff
                        .padding(.top, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.lg)
                }
                if listed.isEmpty {
                    EmptyNote(icon: "icon-reminder", title: "No reminders yet",
                              message: "\(AppConfig.name) can tell you when the next feed or nap is near, or remind you of anything else.")
                } else {
                    FormGroup {
                        ForEach(listed) { reminder in
                            ReminderRow(reminder: reminder, baby: baby) { editing = .edit(reminder) }
                                .transition(Unfold())
                        }
                    }
                    AccountSectionTitle(text: "Add a new reminder")
                }
                FormGroup {
                    ReminderAddRow(title: "Recurring reminder", art: "icon-recurring") { choosesType = true }
                    ReminderAddRow(title: "One-time reminder", art: "icon-hourglass") { editing = .new(.custom, recurring: false) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.card, value: listed.map(\.id))
        }
        .background(Theme.background)
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .sheet(isPresented: $choosesType, onDismiss: {
            // The editor opens once the type sheet has gone, so the two presentations never overlap.
            if let chosen {
                editing = chosen
                self.chosen = nil
            }
        }) {
            ReminderTypeSheet(types: types) { chosen = .new($0, recurring: true) }
        }
        .sheet(item: $editing, onDismiss: { Task { await askOnce() } }) { route in
            ReminderEditor(route: route, profileID: profileID, model: model)
                .presentationBackground(Theme.background)
        }
        .task {
            permission = await Notifications.status()
        }
        .onChange(of: phase) { if phase == .active { Task { permission = await Notifications.status() } } }
    }

    /// The first reminder is the moment to ask; after that the system only repeats the answer. What was
    /// planned before the yes was refused by the system, so it is planned again.
    private func askOnce() async {
        if !listed.isEmpty, await Notifications.status() == .notDetermined, await Notifications.requestPermission() {
            ReminderScheduler.refresh(context: context, model: model)
        }
        permission = await Notifications.status()
    }

    /// A baby on the way does not feed or nap yet, and the parent has reminders of their own.
    private var types: [ReminderType] {
        guard let baby else { return [.pump, .custom] }
        return baby.isBorn ? ReminderType.allCases : [.custom]
    }

    private var notificationsOff: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label {
                Text("Notifications are off for \(AppConfig.name). Turn them on in Settings so reminders can reach you.")
            } icon: {
                Image(systemName: "bell.slash")
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.ink)
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            } label: {
                Text("Open Settings")
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.minTap)
                    .contentShape(.rect)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
