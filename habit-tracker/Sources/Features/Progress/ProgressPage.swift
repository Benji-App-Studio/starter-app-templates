import SwiftData
import SwiftUI

/// What the days add up to, for all habits or for one. The size of a dot always says how much.
struct ProgressPage: View {
    @Binding var path: [Route]

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]
    @Namespace private var sheets
    @State private var range = ProgressRange.week
    @State private var only: UUID?
    /// Which way the reports move when the range changes.
    @State private var goesForward = true

    var body: some View {
        let chosen = habits.filter { only == nil || $0.id == only }
        let items = (chosen.isEmpty ? habits : chosen).map { ProgressItem(habit: $0, record: $0.record(today: model.today)) }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    ScreenHeader(title: "Progress", message: items.count == 1 && habits.count > 1 ? items[0].habit.name : nil) {
                        if habits.count > 1 { habitMenu }
                    }
                    if habits.isEmpty {
                        ProgressEmpty()
                    } else {
                        ranges
                        ZStack(alignment: .top) {
                            report(items)
                                .id(range)
                                .transition(Motion.strip(forward: goesForward, reduceMotion: reduceMotion))
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.barRoom)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: sheets)
        }
        .sensoryFeedback(.selection, trigger: range)
        .sensoryFeedback(.selection, trigger: only)
    }

    @ViewBuilder
    private func report(_ items: [ProgressItem]) -> some View {
        switch range {
        case .week: WeekReport(items: items, today: model.today)
        case .month: MonthReport(items: items, today: model.today)
        case .year: YearReport(items: items, today: model.today)
        }
    }

    private var habitMenu: some View {
        Menu {
            Picker("Habit", selection: $only) {
                Text("All habits").tag(UUID?.none)
                ForEach(habits) { Text($0.name).tag(Optional($0.id)) }
            }
        } label: {
            Image(systemName: "line.3.horizontal.decrease")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(only == nil ? Theme.ink : Theme.paper)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(only == nil ? Theme.paper : Theme.ink, in: .circle)
        }
        .accessibilityLabel("Habit")
        .accessibilityValue(habits.first { $0.id == only }?.name ?? "All habits")
    }

    private var ranges: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(ProgressRange.allCases) { item in
                let isLocked = item.feature != nil && !model.entitled
                Button { choose(item) } label: {
                    HStack(spacing: 5) {
                        Text(item.title)
                        if isLocked { Image(systemName: "lock.fill").font(.system(size: 11, weight: .bold)) }
                    }
                    .font(Theme.Typeface.label)
                    .foregroundStyle(range == item ? Theme.paper : Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .background(range == item ? Theme.ink : Theme.paper, in: .capsule)
                    .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(isLocked ? "\(item.title), Pro" : item.title)
                .accessibilityAddTraits(range == item ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func choose(_ next: ProgressRange) {
        if let feature = next.feature, !model.entitled {
            model.paywallRequest = feature
        } else if next != range {
            goesForward = ProgressRange.allCases.firstIndex(of: next) ?? 0 > ProgressRange.allCases.firstIndex(of: range) ?? 0
            // The report that leaves has to know its way before it starts.
            Task { withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { range = next } }
        }
    }
}
