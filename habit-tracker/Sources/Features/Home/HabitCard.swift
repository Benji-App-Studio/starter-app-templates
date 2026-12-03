import SwiftData
import SwiftUI

/// One habit on Home: a full-width pastel row with its icon, name, progress pill and streak flame.
/// The trailing button adds one (counted habits) or checks it off; the card turns deeper once met.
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

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.sm) {
                    HabitIconTile(icon: habit.icon, color: habit.color)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(habit.name)
                            .font(Theme.Typeface.bodyStrong)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .strikethrough(isSkipped)
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(isSkipped ? "Skipped" : habit.progressText(on: day))
                                .font(Theme.Typeface.micro)
                                .monospacedDigit()
                                .foregroundStyle(Theme.secondary)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.surface.opacity(0.7), in: .capsule)
                                .contentTransition(.numericText())
                            if streak > 0 {
                                HStack(spacing: Theme.Spacing.xxs) {
                                    Image("flame")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: Theme.Size.flame, height: Theme.Size.flame)
                                        .keyframeAnimator(initialValue: 1.0, trigger: flamePulses) { flame, scale in
                                            flame.scaleEffect(scale)
                                        } keyframes: { _ in
                                            CubicKeyframe(Motion.pulsePeak, duration: Motion.pulseUp)
                                            CubicKeyframe(1.0, duration: Motion.pulseDown)
                                        }
                                    Text(streak == 1 ? "1 Day" : "\(streak) Days")
                                        .font(Theme.Typeface.micro)
                                        .foregroundStyle(Theme.streak)
                                        .contentTransition(.numericText(value: Double(streak)))
                                }
                            }
                        }
                    }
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
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.cardMinHeight)
        .background(isMet ? habit.color.fill : habit.color.tint, in: .rect(cornerRadius: Theme.Radius.card))
        .opacity(isSkipped ? Theme.Opacity.ghost : 1)
        .animation(Motion.step, value: isMet)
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

    @ViewBuilder
    private var trailing: some View {
        if counts && !isMet {
            CircleIconButton(symbol: "plus", label: "Add one to \(habit.name)", size: Theme.Size.cardButton) {
                HabitActions.step(habit, by: 1, on: day, in: context)
            }
        } else {
            Button {
                HabitActions.toggleDone(habit, on: day, in: context)
            } label: {
                Image(systemName: isMet ? "checkmark" : "circle")
                    .contentTransition(.symbolEffect(.replace))
                    .font(.system(size: Theme.Size.cardButton * 0.4, weight: .bold))
                    .foregroundStyle(isMet ? Theme.onAccent : Theme.muted)
                    .frame(width: Theme.Size.cardButton, height: Theme.Size.cardButton)
                    .background(isMet ? habit.color.solid : Theme.surface, in: .circle)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isMet ? "Mark \(habit.name) not done" : "Mark \(habit.name) done")
        }
    }
}

/// What a card watches to tell a log apart from switching days.
private struct LogState: Equatable {
    let day: Date
    let value: Int
    let met: Bool
    let streak: Int
}
