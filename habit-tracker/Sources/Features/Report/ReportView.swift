import SwiftData
import SwiftUI

/// Report: Weekly, Monthly or Yearly over a decorated title. Weekly is a habits-by-days grid with the
/// best day and four big numbers; Monthly and Yearly are Pro.
struct ReportView: View {
    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var range: ReportRange = .weekly
    @State private var shown: ReportRange = .weekly

    var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "Report") { EmptyView() } trailing: { EmptyView() }
            Picker("Range", selection: $range) {
                ForEach(ReportRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Theme.Spacing.gutter)
            .onChange(of: range) { _, new in
                if new == .weekly || model.requirePro() { shown = new } else { range = shown }
            }
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    ReportBanner()
                    if habits.isEmpty {
                        Text("Add a habit to see your report.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, Theme.Spacing.xl)
                    } else {
                        switch shown {
                        case .weekly: WeeklyReport(habits: habits)
                        case .monthly: MonthlyReport(habits: habits)
                        case .yearly: YearlyReport(habits: habits)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: shown)
    }
}
