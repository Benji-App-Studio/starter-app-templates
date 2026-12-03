import SwiftData
import SwiftUI

/// One habit on Home: a full-width pastel row with its icon, name, progress pill and streak flame.
/// The trailing button adds one (counted habits) or checks it off; the card turns deeper once met.
struct HabitCard: View {
    let habit: Habit
    let day: Date
    let open: () -> Void

    @Environment(\.modelContext) private var context

    private var isMet: Bool { habit.isMet(on: day) }
    private var isSkipped: Bool { habit.isSkipped(on: day) }
    private var counts: Bool { habit.kind == .build && habit.goal > 1 }
    private var streak: Int { StreakMath.stats(for: habit.record, today: day).currentStreak }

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
                            if streak > 0 {
                                HStack(spacing: Theme.Spacing.xxs) {
                                    Image("flame")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: Theme.Size.flame, height: Theme.Size.flame)
                                    Text(streak == 1 ? "1 Day" : "\(streak) Days")
                                        .font(Theme.Typeface.micro)
                                        .foregroundStyle(Theme.streak)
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
        .sensoryFeedback(.success, trigger: isMet) { old, new in !old && new }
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
