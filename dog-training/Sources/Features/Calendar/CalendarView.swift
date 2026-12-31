import SwiftData
import SwiftUI

/// The care calendar: a week strip, then the chosen day with its events or its health check, and a
/// floating Add event pill. Days slide past each other in the direction of time.
struct CalendarView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CareEvent.date) private var events: [CareEvent]
    @State private var tab: CalendarTab = .events
    @State private var day = Calendar.current.startOfDay(for: .now)
    /// The way the next day or half comes from.
    @State private var forward = true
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
                    PillSegments(options: CalendarTab.allCases, selection: chosenTab) { $0.title }
                    WeekStrip(selection: chosenDay, forward: forward, marked: marked)
                    ZStack(alignment: .top) {
                        page
                            .id(Page(tab: tab, day: day))
                            .transition(TimeSlide(forward: forward))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if tab == .events {
                    FloatingAddButton(title: "Add event") { picksTemplate = true }
                        .transition(Drawer())
                }
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { ChromeButton(symbol: "chevron.down", label: "Close") { dismiss() } }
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
        // Also after the system's question and after a visit to the iPhone's Settings.
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            notificationsOff = await Reminders.currentPermission() == .needsSettings
        }
    }

    private struct Page: Hashable {
        let tab: CalendarTab
        let day: Date
    }

    /// Set through `show`, which knows the way the page comes from.
    private var chosenTab: Binding<CalendarTab> { Binding { tab } set: { show($0) } }
    private var chosenDay: Binding<Date> { Binding { day } set: { show($0) } }

    private func show(_ next: CalendarTab) {
        forward = next == .health
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { tab = next }
    }

    private func show(_ next: Date) {
        guard next != day else { return }
        forward = next > day
        withAnimation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion)) { day = next }
    }

    private func marked(_ date: Date) -> Bool {
        events.contains { EventSchedule.occurs($0, on: date) }
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            switch tab {
            case .events: eventList
            case .health: HealthCheckEditor(day: day)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var eventList: some View {
        if dayEvents.isEmpty {
            EmptyState(pose: .vet, title: "No events", message: "Add vet visits, grooming, medicine and more. You can get a reminder before each one.")
                .card()
        } else {
            RowCard(inset: Theme.Size.iconWell + Theme.Spacing.sm) {
                ForEach(dayEvents) { event in
                    Button { editing = event } label: { EventRow(event: event, day: day) }
                        .buttonStyle(PressStyle())
                }
            }
            if notificationsOff && dayEvents.contains(where: { $0.notifyMinutes != nil }) {
                NotificationsOffNote {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        }
    }
}
