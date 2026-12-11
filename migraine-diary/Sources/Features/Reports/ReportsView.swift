import SwiftData
import SwiftUI

/// Charts from the person's own records for a chosen period. Counts are free; the pattern cards
/// (triggers, symptoms, what helped, timing, where it hurts) are Hushday Plus.
struct ReportsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Attack.start) private var attacks: [Attack]
    @State private var period: ReportPeriod = .days30

    private var stats: DiaryStats { DiaryStats(attacks: attacks, period: period) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Picker("Period", selection: $period) {
                        ForEach(ReportPeriod.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if stats.isEmpty {
                        EmptyState(art: "pose-calm", title: "Nothing to chart yet",
                                   message: attacks.isEmpty
                                       ? "Your charts fill in as you log. Even a few records start to show a picture."
                                       : "No attacks recorded in this period. Try a longer one.",
                                   actionTitle: attacks.isEmpty ? "Log an attack" : nil) { model.startLog() }
                            .padding(.top, Theme.Spacing.md)
                    } else {
                        content
                    }
                    Text("Counts from your own entries. They describe what you logged; they are not medical findings.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.faint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Reports")
            .motion(Motion.screen, value: period)
            .sensoryFeedback(.selection, trigger: period)
            .onAppear { model.viewedReports = true }
        }
    }

    @ViewBuilder
    private var content: some View {
        StatGrid(stats: stats)
        ChartCard(title: "Attacks", subtitle: period == .all && stats.dayCount > 182 ? "Per month" : "Per week") {
            CountBarChart(buckets: period == .all && stats.dayCount > 182 ? stats.monthly : stats.weekly,
                          color: Theme.accent, unit: "attacks")
        }
        ChartCard(title: "Days with medication", subtitle: "Per week. Worth keeping an eye on with your doctor.") {
            CountBarChart(buckets: stats.weeklyMedicationDays, color: Theme.warm, unit: "days")
        }
        Text("Patterns")
            .font(Theme.Typeface.title2)
            .foregroundStyle(Theme.ink)
            .padding(.top, Theme.Spacing.xs)
        if model.entitled {
            ChartCard(title: "Possible triggers you logged", subtitle: "How often each came up before an attack") {
                RankedBars(items: Array(stats.topTriggers.prefix(6)), color: Theme.accent, empty: "No triggers logged in this period")
            }
            ChartCard(title: "Symptoms you logged") {
                RankedBars(items: Array(stats.topSymptoms.prefix(6)), color: Theme.accent, empty: "No symptoms logged in this period")
            }
            ChartCard(title: "What you marked as helpful", subtitle: "Your own ratings of medication and other things you tried") {
                HelpfulBars(items: Array(stats.helpful.prefix(6)))
            }
            ChartCard(title: "When attacks started") {
                RankedBars(items: stats.timeOfDay, color: Theme.warm, sorted: false, empty: "")
            }
            ChartCard(title: "Day of the week") {
                RankedBars(items: stats.weekdays, color: Theme.warm, sorted: false, empty: "")
            }
            ChartCard(title: "Where it hurt") {
                RankedBars(items: Array(stats.zones.prefix(6)), color: Theme.accent, empty: "No areas marked in this period")
            }
        } else {
            LockedCard(title: "Possible triggers you logged",
                       detail: "See which triggers you log most often before an attack.")
            LockedCard(title: "What you marked as helpful",
                       detail: "Every medication and relief you rated, side by side.")
            LockedCard(title: "Timing and where it hurts",
                       detail: "Time of day, day of the week and the areas you mark, from your own records.")
        }
    }
}
