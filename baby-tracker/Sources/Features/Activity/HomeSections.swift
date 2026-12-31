import SwiftData
import SwiftUI

/// Activity for one profile. Reads only its last days, so a year of logging does not slow the home screen.
struct HomeSections: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Query private var entries: [LogEntry]
    @Query private var reminders: [Reminder]

    init(profile: Profile, since: Date) {
        self.profile = profile
        let id = profile.id, nap = ReminderType.nap.rawValue
        _entries = Query(filter: #Predicate { $0.profileID == id && ($0.start >= since || $0.timerStartedAt != nil) }, sort: \.start, order: .reverse)
        _reminders = Query(filter: #Predicate { $0.profileID == id && $0.typeRaw == nap && $0.isOn && $0.isRecurring })
    }

    private var tracked: [LogEntry] { entries.filter { entry in model.activities.contains { $0.kind == entry.kind } } }

    var body: some View {
        let list = tracked
        let tiles = model.visibleCards(parent: profile.isParent).filter(CardKind.quick.contains)
        let today = list.filter { $0.falls(in: DayStats.span(of: model.today)) }
        NestHero(profile: profile, entries: list, nap: reminders.first)
        QuickTiles(cards: tiles, entries: list, profileID: profile.id)
        if !today.isEmpty { TodayList(entries: today) }
        KeepsakeRows(profile: profile)
        SecondaryButton(title: "Edit activities") { navigator.sheet = .activities }
    }
}
