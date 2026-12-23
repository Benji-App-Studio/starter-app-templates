import SwiftData
import SwiftUI

/// The selected baby's reminders, each with an on/off switch, then the two ways to add one:
/// recurring (feed, nap, pump, custom) and one-time.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \Reminder.createdAt) private var reminders: [Reminder]
    @State private var editing: ReminderRoute?
    @State private var choosesType = false
    @State private var chosen: ReminderRoute?
    @State private var permission: Bool?

    private var profileID: UUID {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum).id
    }

    private var babyName: String {
        babies.first { $0.id == profileID }?.name ?? "your baby"
    }

    /// Recurring first, then one-time, each in the order they were made.
    private var listed: [Reminder] {
        let mine = reminders.filter { $0.profileID == profileID }
        return mine.filter(\.isRecurring) + mine.filter { !$0.isRecurring }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if permission == false {
                    notificationsOff
                        .padding(.top, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.lg)
                }
                if !listed.isEmpty {
                    FormGroup {
                        ForEach(listed) { reminder in
                            ReminderRow(reminder: reminder, babyName: babyName) { editing = .edit(reminder) }
                                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                        }
                    }
                    Text("Add a new reminder")
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.top, Theme.Spacing.xl)
                        .padding(.bottom, Theme.Spacing.md)
                        .accessibilityAddTraits(.isHeader)
                }
                FormGroup {
                    ReminderAddRow(title: "Recurring reminder", symbol: "icon-recurring") { choosesType = true }
                    ReminderAddRow(title: "One-time reminder", symbol: "icon-hourglass") { editing = .new(.custom, recurring: false) }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .environment(\.formBleeds, true)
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
            ReminderTypeSheet { chosen = .new($0, recurring: true) }
        }
        .sheet(item: $editing) { route in
            ReminderEditor(route: route, profileID: profileID, babyName: babyName)
        }
        .task {
            if await Notifications.status() == .notDetermined { await Notifications.requestPermission() }
            permission = await Notifications.status() == .authorized
        }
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
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
    }
}
