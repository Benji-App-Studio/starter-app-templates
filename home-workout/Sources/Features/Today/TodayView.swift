import SwiftData
import SwiftUI

/// The first tab. An accent header carries the title, the plan and week, the streak, and this
/// week's days; today's workout sits on a white card that overlaps it, then the plan below.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \WorkoutSession.startedAt, order: .reverse) private var sessions: [WorkoutSession]

    var body: some View {
        let trainer = Trainer(model: model, sessions: sessions)
        GeometryReader { proxy in
            NavigationStack {
                ScrollView {
                    VStack(spacing: 0) {
                        header(trainer, topInset: proxy.safeAreaInsets.top)
                        VStack(spacing: Theme.Spacing.lg) {
                            TodayCard(trainer: trainer)
                            if model.entitled {
                                PlanProgressCard(trainer: trainer)
                            } else {
                                UpsellCard(planTitle: trainer.plan.title) { model.requestPro() }
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, -Theme.Spacing.section * 2)
                        .padding(.bottom, Theme.Spacing.xl)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .ignoresSafeArea(edges: .top)
                // Scrolled rows pass under this strip, not under the clock and the battery.
                .overlay(alignment: .top) {
                    Theme.accent
                        .frame(height: proxy.safeAreaInsets.top)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .ignoresSafeArea(edges: .top)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .background(Theme.background)
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(for: String.self) { id in
                    if let workout = Workout.with(id: id) {
                        WorkoutDetailView(workout: workout)
                    }
                }
            }
        }
    }

    private func header(_ trainer: Trainer, topInset: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(alignment: .center) {
                Text("Today")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.onAccent)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: Theme.Spacing.sm)
                streakChip(trainer)
            }
            Text(eyebrow(trainer))
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.onAccentSecondary)
            HeaderWeek(sessions: sessions, workoutDays: model.workoutDays)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, topInset + Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.section * 2 + Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Reaches above the top so a pull-down shows more red, not a gap.
        .background(Theme.accent.padding(.top, -600))
    }

    private func streakChip(_ trainer: Trainer) -> some View {
        let streak = trainer.streak
        return Button { model.tab = .progress } label: {
            HStack(spacing: Theme.Spacing.xs) {
                Image(decorative: "badge-streak")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                Text("\(streak.days)")
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                HeartsView(hearts: streak.hearts, size: 15)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: 36)
            .background(Theme.surface, in: .capsule)
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak.days) day streak, \(streak.hearts) of \(Streak.heartsPerMonth) hearts left")
        .accessibilityHint("Opens Progress")
        .accessibilityAddTraits(.isButton)
    }

    private func eyebrow(_ trainer: Trainer) -> String {
        guard model.entitled else { return "Classic Seven, free every day" }
        let perWeek = max(1, model.workoutDays.count)
        let week = min(trainer.plan.weeks, trainer.planSessionsDone / perWeek + 1)
        return "\(trainer.plan.title), week \(week) of \(trainer.plan.weeks)"
    }
}

/// This week in the header: a letter a day, today in a white capsule, a dot under each workout day
/// and a check under each finished one.
private struct HeaderWeek: View {
    let sessions: [WorkoutSession]
    let workoutDays: Set<Int>

    private var days: [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? calendar.startOfDay(for: .now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        let calendar = Calendar.current
        let done = Set(sessions.map { calendar.startOfDay(for: $0.startedAt) })
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                let isDone = done.contains(day)
                let isWorkoutDay = workoutDays.contains(calendar.component(.weekday, from: day))
                let isToday = calendar.isDateInToday(day)
                VStack(spacing: 6) {
                    Text(day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isToday ? Theme.accent : Theme.onAccent.opacity(isWorkoutDay ? 1 : 0.7))
                        .frame(width: 44, height: 36)
                        .background(isToday ? Color.white : .clear, in: .capsule)
                    Group {
                        if isDone {
                            Image(systemName: "checkmark")
                                .font(.caption2.weight(.heavy))
                        } else {
                            Circle().frame(width: 6, height: 6).opacity(isWorkoutDay ? 1 : 0)
                        }
                    }
                    .foregroundStyle(Theme.onAccent)
                    .frame(height: 10)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label(day, isDone: isDone, isWorkoutDay: isWorkoutDay, isToday: isToday))
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func label(_ day: Date, isDone: Bool, isWorkoutDay: Bool, isToday: Bool) -> String {
        let name = (isToday ? "Today, " : "") + day.formatted(.dateTime.weekday(.wide))
        if isDone { return "\(name), workout done" }
        return isWorkoutDay ? "\(name), workout day" : "\(name), rest day"
    }
}
