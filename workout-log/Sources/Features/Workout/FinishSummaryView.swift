import SwiftData
import SwiftUI

/// The chain after Finish, one moment per page: the celebration with the session's numbers, the
/// rank reveal (only when something ranked up), the streak, then XP and level. The pinned button
/// moves through them; the last one closes the workout. One success haptic on each new page.
struct FinishSummaryView: View {
    let workout: Workout
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(filter: #Predicate<Workout> { $0.finishedAt != nil }) private var finished: [Workout]
    @Query private var meals: [Meal]
    @Query private var customExercises: [CustomExercise]
    @Query private var weighIns: [BodyWeightEntry]
    @State private var page = FinishPage.hustle

    var body: some View {
        let index = ExerciseIndex(custom: customExercises)
        let rankUps = RankUp.changes(
            after: workout,
            finished: finished,
            index: index,
            bodyweightKg: Bodyweight.current(weighIns, profile: model.profile)
        )
        let pages = FinishPage.allCases.filter { $0 != .ranks || !rankUps.isEmpty }

        ZStack {
            HeroBackdrop(showsRays: page == .hustle)
            Group {
                switch page {
                case .hustle:
                    FinishHustlePage(workout: workout, index: index, units: model.units)
                case .ranks:
                    FinishRankPage(changes: rankUps)
                case .streak:
                    FinishStreakPage(workouts: finished)
                case .progress:
                    FinishProgressPage(
                        workout: workout,
                        totalXP: ProgressMath.totalXP(finished, bonus: model.bonusXP),
                        quests: QuestMath.daily(workouts: finished, meals: meals)
                    )
                }
            }
            .id(page)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack(spacing: Theme.Spacing.sm) {
                if page == .hustle {
                    ShareLink(item: shareText) {
                        Image(systemName: "square.and.arrow.up")
                            .font(Theme.Icon.bar)
                            .frame(width: Theme.Size.primaryButton - Theme.Size.buttonLip,
                                   height: Theme.Size.primaryButton - Theme.Size.buttonLip)
                            .foregroundStyle(Theme.ink)
                    }
                    .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline))
                    .accessibilityLabel("Share workout")
                }
                PrimaryButton(title: page.buttonTitle) { advance(in: pages) }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.success, trigger: page)
    }

    private func advance(in pages: [FinishPage]) {
        guard let at = pages.firstIndex(of: page), at + 1 < pages.count else {
            onContinue()
            return
        }
        withAnimation(reduceMotion ? Motion.quick : Motion.screen) { page = pages[at + 1] }
    }

    private var shareText: String {
        let volume = Formats.volume(workout.volumeKg, model.units)
        return "\(workout.name): \(Formats.duration(workout.duration)), \(volume) \(model.units.rawValue) lifted, "
            + "\(workout.completedSets.count) sets. Logged with \(AppConfig.name)."
    }
}
