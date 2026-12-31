import SwiftUI
import SwiftData

/// Home: Noa's room at this hour, with the one class for now on its floor. Below it lie your mat, your
/// program, the classes you scheduled, and rows picked from your answers.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.now) private var now
    @Query(sort: \ClassSession.startedAt, order: .reverse) private var sessions: [ClassSession]
    @Query(sort: \ScheduledClass.date) private var scheduled: [ScheduledClass]
    @State private var start: ClassStart
    @State private var choosing = false

    /// `isWaiting` when Home is still behind the last step before the app.
    init(isWaiting: Bool) {
        _start = State(initialValue: ClassStart(isAway: isWaiting))
    }

    private var stats: StretchStats { StretchStats(sessions: sessions) }

    /// From one hour ago, so a class you are just late for is still there.
    private var upcoming: [ScheduledClass] {
        scheduled.filter { $0.date > now.addingTimeInterval(-3600) }
    }

    var body: some View {
        let plan = TodayPlan(program: model.activeProgram, sessions: sessions, now: now)
        let hour = RoomHour(at: now)
        RoomPage(art: plan?.item.art ?? "noa-wave", hour: hour, start: start) {
            if let plan {
                TodayFloor(plan: plan, hour: hour, onStart: { begin(plan) }, onOther: { choosing = true })
            }
        } page: {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                MyMatCard(sessions: sessions)
                programs
                if !upcoming.isEmpty {
                    ScheduledSection(items: upcoming)
                }
                ForEach(HomeRow.rows(for: model)) { row in
                    ClassStrip(title: row.title, classes: row.classes)
                }
                if model.sleep?.isShort == true, let sleep = Catalog.program("better-sleep"), model.activeProgramID != sleep.id {
                    SleepTipCard(program: sleep)
                }
                if let water = model.water {
                    Label(water.tip, systemImage: "drop.fill")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .card()
                }
                ClassStrip(title: "New classes", classes: Catalog.newClasses, seeAll: "All new")
            }
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .sheet(isPresented: $choosing) { HelpMeChooseSheet() }
        .presentsClass(start)
        .onChange(of: model.stage) { _, stage in
            if stage == .app { start.comeBack() }
        }
    }

    /// Your program, or the one that fits your answers. The challenge has its own card until it is yours.
    private var programs: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let program = model.activeProgram {
                card(program, label: "My program")
            } else if let program = model.recommendedProgram {
                card(program, label: "Picked for you")
            }
            if let challenge = Catalog.challenge, challenge.id != model.activeProgramID {
                card(challenge, label: "Challenge")
            }
        }
    }

    private func card(_ program: StretchProgram, label: String) -> some View {
        ProgramCard(program: program, completed: stats.completedDays(of: program.id), label: label, source: "home")
    }

    private func begin(_ plan: TodayPlan) {
        start.start(plan.item, program: plan.program, day: plan.day, model: model)
    }
}
