import SwiftData
import SwiftUI

/// One habit on Home: a pale pastel row that fills with a deeper pastel, left to right, as the day's
/// goal is logged. Icon, name and an outlined progress pill sit left; the streak flame sits top-right.
/// The trailing button adds one (counted habits) or checks it off.
struct HabitCard: View {
    let habit: Habit
    let day: Date
    /// False while a habit page covers Home, so the page alone plays the haptic for a log.
    var playsFeedback = true
    let open: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Counts streak increases; each one plays the flame's single pulse.
    @State private var flamePulses = 0

    private var isMet: Bool { habit.isMet(on: day) }
    private var isSkipped: Bool { habit.isSkipped(on: day) }
    private var counts: Bool { habit.kind == .build && habit.goal > 1 }
    private var streak: Int { StreakMath.stats(for: habit.record, today: day).currentStreak }
    private var log: LogState { LogState(day: day, value: habit.value(on: day), met: isMet, streak: streak) }

    /// How much of the card is filled: today's share of the goal, or all of it once met.
    private var progress: Double {
        if isMet { return 1 }
        guard habit.kind == .build, !isSkipped else { return 0 }
        return min(Double(habit.value(on: day)) / Double(max(habit.goal, 1)), 1)
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.sm) {
                    HabitIconTile(icon: habit.icon, color: habit.color)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(habit.name)
                            .font(Theme.Typeface.bodyMedium)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .strikethrough(isSkipped)
                        Text(isSkipped ? "Skipped" : habit.progressText(on: day))
                            .font(Theme.Typeface.micro)
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                            .padding(.horizontal, Theme.Spacing.xs - Theme.Spacing.xxs / 2)
                            .padding(.vertical, Theme.Spacing.xxs / 2)
                            .background(Theme.surface.opacity(0.55), in: .capsule)
                            .overlay(Capsule().stroke(habit.color.solid.opacity(0.35), lineWidth: Theme.Line.hairline))
                            .contentTransition(.numericText())
                    }
                    // Long names stop short of the streak badge in the top corner.
                    .padding(.trailing, streak > 0 ? Theme.Spacing.lg : 0)
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityHint("Opens the habit")

            trailing
        }
        .padding(.leading, Theme.Spacing.sm)
        .padding(.trailing, Theme.Spacing.xxs)
        .frame(minHeight: Theme.Size.cardMinHeight)
        .overlay(alignment: .topTrailing) { streakBadge }
        .background { progressFill }
        .clipShape(.rect(cornerRadius: Theme.Radius.row))
        .opacity(isSkipped ? Theme.Opacity.ghost : 1)
        .animation(Motion.unlessReduced(Motion.fill, reduceMotion), value: progress)
        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: log)
        .onChange(of: log) { old, new in
            if !reduceMotion, old.day == new.day, new.streak > old.streak { flamePulses += 1 }
        }
        // Switching days changes every card without a log, so feedback plays only within one day.
        .sensoryFeedback(trigger: log) { old, new in
            guard playsFeedback, old.day == new.day else { return nil }
            if !old.met && new.met { return .success }
            return new.value != old.value ? .impact(weight: .light) : nil
        }
    }

    /// The pale card with the deeper pastel growing left to right as the day's goal fills.
    private var progressFill: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                habit.color.tint
                habit.color.fill.frame(width: proxy.size.width * progress)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var streakBadge: some View {
        if streak > 0 {
            HStack(spacing: Theme.Spacing.xxs / 2) {
                Image("flame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.flame - Theme.Spacing.xxs, height: Theme.Size.flame - Theme.Spacing.xxs)
                    .keyframeAnimator(initialValue: 1.0, trigger: flamePulses) { flame, scale in
                        flame.scaleEffect(scale)
                    } keyframes: { _ in
                        CubicKeyframe(Motion.pulsePeak, duration: Motion.pulseUp)
                        CubicKeyframe(1.0, duration: Motion.pulseDown)
                    }
                Text(streak == 1 ? "1 Day" : "\(streak) Days")
                    .font(Theme.Typeface.micro)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink.opacity(0.7))
                    .contentTransition(.numericText(value: Double(streak)))
            }
            .padding(.top, Theme.Spacing.xxs + Theme.Spacing.xxs / 2)
            .padding(.trailing, Theme.Spacing.sm)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Streak, \(streak) days")
        }
    }

    @ViewBuilder
    private var trailing: some View {
        let showsPlus = counts && !isMet
        Button {
            if showsPlus {
                HabitActions.step(habit, by: 1, on: day, in: context)
            } else {
                HabitActions.toggleDone(habit, on: day, in: context)
            }
        } label: {
            Image(systemName: showsPlus ? "plus" : "checkmark")
                .contentTransition(.symbolEffect(.replace))
                .font(.system(size: Theme.Size.cardTrailing * 0.42, weight: .bold))
                .foregroundStyle(isMet ? Theme.onAccent : (showsPlus ? habit.color.solid : Theme.track))
                .frame(width: Theme.Size.cardTrailing, height: Theme.Size.cardTrailing)
                .background(isMet ? habit.color.solid : Theme.surface, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .offset(y: streak > 0 ? Theme.Size.cardTrailingDrop : 0)
        .accessibilityLabel(showsPlus ? "Add one to \(habit.name)" : (isMet ? "Mark \(habit.name) not done" : "Mark \(habit.name) done"))
    }
}

/// What a card watches to tell a log apart from switching days.
private struct LogState: Equatable {
    let day: Date
    let value: Int
    let met: Bool
    let streak: Int
}
