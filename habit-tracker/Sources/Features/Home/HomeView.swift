import SwiftData
import SwiftUI

/// Today: the filter pill, the week strip, a pastel card per habit due on the chosen day, and the
/// hidden habits folded away at the bottom. Tapping a card opens the habit page.
struct HomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let addHabit: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.sortOrder) private var habits: [Habit]
    @State private var day = DayMath.startOfDay(.now)
    @State private var filter: HomeFilter = .all
    @State private var showsHidden = false
    @State private var path: [UUID] = []
    @State private var showsMoods = false
    @State private var loggingMood = false

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                header
                WeekStrip(selection: $day, habits: habits.filter { !$0.isHidden })
                content
            }
            .background(Theme.background)
            // The smiley lives on the Home root only; a pushed habit page covers it.
            .overlay(alignment: .bottomTrailing) {
                MoodButton { loggingMood = true }
                    .padding(.trailing, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.md)
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let habit = habits.first(where: { $0.id == id }) {
                    HabitPageView(habit: habit, day: day)
                }
            }
            .sheet(isPresented: $showsMoods) { NavigationStack { MoodsView(closable: true) } }
            .sheet(isPresented: $loggingMood) { MoodPickerSheet() }
            .onChange(of: model.dataGeneration) { path = [] }
            .onChange(of: path.isEmpty) { _, isRoot in model.pageOpen = !isRoot }
            .sheet(isPresented: showsCoach) {
                CoachMarkSheet { model.coachDone = true }
            }
        }
    }

    /// The tips appear once, the first time Home has a habit.
    private var showsCoach: Binding<Bool> {
        Binding(isPresented: !model.coachDone && !habits.isEmpty && path.isEmpty) { model.coachDone = true }
    }

    private var isToday: Bool { DayMath.daysBetween(day, .now) == 0 }

    private var header: some View {
        ScreenHeader(title: isToday ? "Today" : day.formatted(.dateTime.month(.abbreviated).day())) {
            Menu {
                Picker("Show", selection: $filter) {
                    ForEach(HomeFilter.allCases) { Text($0.title).tag($0) }
                }
            } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(filter.title)
                    Image(systemName: "chevron.down").font(Theme.Typeface.micro).accessibilityHidden(true)
                }
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.sm)
                .background(Theme.accent, in: .capsule)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .accessibilityLabel("Filter, \(filter.title)")
        } trailing: {
            Button { showsMoods = true } label: {
                Image("mood-good")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.moodFaceSmall, height: Theme.Size.moodFaceSmall)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Moods")
        }
    }

    private var due: [Habit] {
        habits.filter { !$0.isHidden && $0.daySet.contains(DayMath.weekday(day)) && filter.includes($0, on: day) }
    }

    private var hidden: [Habit] {
        habits.filter { $0.isHidden && $0.daySet.contains(DayMath.weekday(day)) }
    }

    @ViewBuilder
    private var content: some View {
        if habits.isEmpty {
            HomeEmptyState(title: "No habits yet", message: "Tap + to add your first habit.", showsTip: !model.tipDone)
        } else if due.isEmpty && hidden.isEmpty {
            HomeEmptyState(title: "Nothing for now", message: "No habits for this time period.", showsTip: false)
        } else {
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.sm + Theme.Spacing.xxs / 2) {
                    ForEach(due) { card($0) }
                    if !hidden.isEmpty {
                        hiddenHeader
                        if showsHidden {
                            ForEach(hidden) { card($0).transition(Motion.stepTransition(reduceMotion: reduceMotion)) }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func card(_ habit: Habit) -> some View {
        HabitCard(habit: habit, day: day, playsFeedback: path.isEmpty) {
            path.append(habit.id)
        }
        .contextMenu {
            Button(habit.isSkipped(on: day) ? "Undo skip" : "Skip today", systemImage: "forward.end") {
                HabitActions.toggleSkip(habit, on: day, in: context)
            }
            Button(habit.isHidden ? "Unhide" : "Hide", systemImage: habit.isHidden ? "eye" : "eye.slash") {
                HabitActions.setHidden(!habit.isHidden, for: habit, in: context)
            }
            Button("Archive", systemImage: "archivebox") {
                HabitActions.setArchived(true, for: habit, remindersEnabled: model.remindersEnabled, in: context)
            }
        }
    }

    private var hiddenHeader: some View {
        Button {
            withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { showsHidden.toggle() }
        } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Rectangle().fill(Theme.hairline).frame(height: Theme.Line.hairline)
                HStack(spacing: Theme.Spacing.xxs) {
                    Text("Hidden habits · \(hidden.count)")
                    Image(systemName: "chevron.down")
                        .font(Theme.Typeface.micro)
                        .rotationEffect(.degrees(showsHidden ? 180 : 0))
                }
                .fixedSize()
                Rectangle().fill(Theme.hairline).frame(height: Theme.Line.hairline)
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.muted)
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .padding(.top, Theme.Spacing.xs)
        .accessibilityLabel(showsHidden ? "Hide hidden habits" : "Show \(hidden.count) hidden habits")
    }
}
