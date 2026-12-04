import SwiftData
import SwiftUI

/// The moment after Finish: Kip cheering on the violet backdrop, three cards for duration, XP and
/// volume, then the records the session set, any ranks it raised and today's quests. Continue closes
/// the workout. One success haptic when it appears.
struct FinishSummaryView: View {
    let workout: Workout
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var finished: [Workout]
    @Query private var meals: [Meal]
    @Query private var customExercises: [CustomExercise]
    @Query private var weighIns: [BodyWeightEntry]
    @State private var appeared = false

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let records = workout.orderedSets.filter(\.isPR)
        let rankUps = RankUp.changes(
            after: workout,
            finished: finished,
            index: index,
            bodyweightKg: Bodyweight.current(weighIns, profile: model.profile)
        )
        let quests = QuestMath.daily(workouts: finished, meals: meals)

        ZStack {
            HeroBackdrop()
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text("Well lifted!")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.onHero)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(workout.name) · \(Formats.relativeDate(workout.startedAt))")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.onHeroMuted)
                            .lineLimit(1)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.lg)

                    Mascot(pose: .cheer, size: Theme.Size.mascotLarge, breathes: true)

                    HStack(spacing: Theme.Spacing.xs) {
                        FinishStatCard(title: "Duration", value: Formats.duration(workout.duration), tint: Theme.select)
                        FinishStatCard(title: "XP", value: "+\(ProgressMath.xp(for: workout))", tint: Theme.gold)
                        FinishStatCard(title: "Volume", value: "\(Formats.volume(workout.volumeKg, model.units)) \(model.units.rawValue)", tint: Theme.accent)
                    }

                    Group {
                        if !records.isEmpty {
                            RecordsPanel(sets: records, index: index, units: model.units)
                        }
                        if !rankUps.isEmpty {
                            card(title: rankUps.count == 1 ? "Rank up" : "\(rankUps.count) rank ups", symbol: "chevron.up.2", tint: Theme.success) {
                                ForEach(rankUps) { change in
                                    TableDivider()
                                    RankUpRow(change: change)
                                }
                            }
                        }
                        if !quests.isEmpty {
                            card(title: "Today's quests", symbol: "flag.checkered", tint: Theme.gold) {
                                ForEach(quests) { quest in
                                    TableDivider()
                                    QuestProgressRow(quest: quest)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared || reduceMotion ? 0 : Motion.rise)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onContinue)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(reduceMotion ? Motion.quick : Motion.screen) { appeared = true }
        }
        .sensoryFeedback(.success, trigger: appeared) { _, new in new }
    }

    private func card(title: String, symbol: String, tint: Color, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.label)
                .foregroundStyle(tint)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget, alignment: .leading)
            rows()
        }
        .cardBackground()
    }
}
