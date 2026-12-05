import SwiftData
import SwiftUI

/// Plays a routine: each pose with its cue and a countdown ring, pause, skip, then "Well done".
/// Finishing writes the routine to today's log, which Mine counts as a workout.
struct RoutinePlayer: View {
    let routine: Routine
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var remaining: Int
    @State private var isPaused = false
    @State private var isFinished = false

    init(routine: Routine) {
        self.routine = routine
        _remaining = State(initialValue: routine.poses.first?.seconds ?? 0)
    }

    private var pose: RoutinePose { routine.poses[index] }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Text(isFinished ? "" : "Pose \(index + 1) of \(routine.poses.count)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Spacer()
                CloseButton { dismiss() }
            }
            if isFinished {
                RoutineCompleted(routine: routine) { dismiss() }
                    .transition(.opacity)
            } else {
                Spacer(minLength: 0)
                CycleRing(
                    progress: 1 - Double(remaining) / Double(max(pose.seconds, 1)),
                    color: Theme.accent,
                    size: Theme.Size.heroArt,
                    lineWidth: Theme.Stroke.bigRing
                ) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Mascot(pose: .yoga, size: Theme.Size.smallArt * 1.4)
                        Text(Duration.seconds(remaining).formatted(.time(pattern: .minuteSecond)))
                            .font(Theme.Typeface.title.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(countsDown: true))
                    }
                }
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(pose.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(pose.cue)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                }
                .id(index)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                Spacer(minLength: 0)
                HStack(spacing: Theme.Spacing.md) {
                    Button {
                        isPaused.toggle()
                    } label: {
                        Label(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.accent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .background(Theme.accentSoft, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                    Button(action: advance) {
                        Label(index + 1 < routine.poses.count ? "Next" : "Finish", systemImage: "forward.fill")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .background(Theme.accent, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: index)
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: isFinished)
        .task(id: TickKey(index: index, isPaused: isPaused, isFinished: isFinished)) {
            guard !isPaused, !isFinished else { return }
            while remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                withAnimation(Motion.tick) { remaining -= 1 }
            }
            advance()
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: index)
        .sensoryFeedback(.success, trigger: isFinished) { _, new in new }
        .sensoryFeedback(.selection, trigger: isPaused)
        .persistentSystemOverlays(.hidden)
    }

    private func advance() {
        if index + 1 < routine.poses.count {
            index += 1
            remaining = routine.poses[index].seconds
        } else {
            finish()
        }
    }

    private func finish() {
        guard !isFinished else { return }
        let log = DayLogs.log(for: .now, in: context)
        log.workouts.append(routine.id)
        try? context.save()
        isFinished = true
    }
}
