import SwiftData
import SwiftUI

/// The care calendar: a week strip, then the day's events (with Add event) or the day's health
/// check.
struct CalendarView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query(sort: \CareEvent.date) private var events: [CareEvent]
    @State private var tab: CalendarTab = .events
    @State private var day = Calendar.current.startOfDay(for: .now)
    @State private var addingKind: CareEventKind?
    @State private var picksTemplate = false
    @State private var editing: CareEvent?
    /// Notifications are off in iOS Settings, so event reminders will not arrive.
    @State private var notificationsOff = false

    private var dayEvents: [CareEvent] {
        events.filter { EventSchedule.occurs($0, on: day) }
            .sorted { EventSchedule.time(of: $0, on: day) < EventSchedule.time(of: $1, on: day) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("Section", selection: $tab) {
                        ForEach(CalendarTab.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    WeekStrip(selection: $day, marked: markedDays)
                    Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    switch tab {
                    case .events: eventList
                    case .health: HealthCheckEditor(day: day).id(day)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.quick, value: tab)
                .animation(Motion.quick, value: day)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { CloseButton { dismiss() } }
            }
            .sheet(isPresented: $picksTemplate) {
                EventTemplateSheet { kind in
                    picksTemplate = false
                    addingKind = kind
                }
            }
            .sheet(item: $addingKind) { kind in EventEditor(kind: kind, day: day) }
            .sheet(item: $editing) { event in EventEditor(event: event) }
        }
        .sensoryFeedback(.selection, trigger: day)
        .task(id: editing == nil && addingKind == nil) {
            notificationsOff = await Reminders.currentPermission() == .needsSettings
        }
    }

    /// Days in the strip's week with at least one event.
    private var markedDays: Set<Date> {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: day)?.start ?? day
        return Set((0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
            .filter { date in events.contains { EventSchedule.occurs($0, on: date) } })
    }

    @ViewBuilder private var eventList: some View {
        if dayEvents.isEmpty {
            EmptyState(pose: .vet, title: "No events", message: "Add vet visits, grooming, medicine and more. You can get a reminder before each one.")
        } else {
            if notificationsOff && dayEvents.contains(where: { $0.notifyMinutes != nil }) {
                NotificationsOffNote {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(dayEvents) { event in
                    Button { editing = event } label: { EventRow(event: event, day: day) }
                        .buttonStyle(PressStyle())
                        .transition(.opacity)
                }
            }
            .motion(Motion.quick, value: dayEvents.count)
        }
        PrimaryButton(title: "Add event") { picksTemplate = true }
    }
}
