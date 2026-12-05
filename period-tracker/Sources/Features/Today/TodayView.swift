import SwiftData
import SwiftUI

/// Today, as the reference lays it out: settings, date and bell over a themed backdrop; the
/// fertility line; the big countdown with "Period starts"/"Period ends" and Posy; a carousel with
/// the cycle-day ring and reads for this phase; "How are you feeling today?"; and where you are in
/// your cycle.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var showsCycleDay = false
    @State private var showsEditPeriod = false
    @State private var article: Article?

    private var math: CycleMath { CycleMath(logs: logs, model: model) }
    private var todayLog: DayLog? { logs.first { DayKey.isSameDay($0.day, .now) } }

    var body: some View {
        let math = math
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    TodayTopBar(onSettings: { model.showsSettings = true })
                    TodayHero(math: math, onStart: startPeriod, onEnd: endPeriod)
                    TodayCarousel(
                        math: math,
                        onCycleDay: { showsCycleDay = true },
                        onArticle: { article = $0 },
                        onExplore: { model.tab = .selfCare }
                    )
                    FeelingCard(log: todayLog, onAdd: { model.openLog() }, onReport: { model.tab = .mine })
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .animation(Motion.quick, value: todayLog?.hasDetails ?? false)
                    PhaseCard(math: math, pmsSymptoms: model.pmsSymptoms, onAddPeriod: { showsEditPeriod = true })
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(alignment: .top) {
                VStack(spacing: 0) {
                    model.homeTheme.gradient.frame(height: 520)
                    Theme.background
                }
                .ignoresSafeArea()
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .sheet(isPresented: $showsCycleDay) {
                CycleDaySheet(math: math, onRoutine: { model.tab = .selfCare })
            }
            .sheet(isPresented: $showsEditPeriod) {
                EditPeriodSheet()
            }
            .fullScreenCover(item: $article) { article in
                ArticleReader(article: article)
            }
        }
    }

    /// "Period starts": today and the usual number of days after it become period days.
    private func startPeriod() {
        DayLogs.markPeriod(from: .now, count: math.averagePeriod, in: context)
    }

    /// "Period ends": today is the last period day.
    private func endPeriod() {
        DayLogs.endPeriod(on: .now, logs: logs, in: context)
    }
}
