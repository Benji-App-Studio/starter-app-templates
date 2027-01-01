import SwiftUI

/// Habits that are not on the press today: not due, or hidden. Folded until someone asks.
struct QuietHabits: View {
    let title: String
    let habits: [Habit]
    let detail: (Habit) -> String
    let open: (Habit) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { isOpen.toggle() }
            } label: {
                HStack {
                    Text("\(title) (\(habits.count))")
                        .font(Theme.Typeface.name)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.down")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.secondary)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: 52)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityValue(isOpen ? "Open" : "Closed")
            if isOpen {
                VStack(spacing: 0) {
                    ForEach(habits) { habit in
                        Button { open(habit) } label: { HabitRow(habit: habit, detail: detail(habit)) }
                            .buttonStyle(PressStyle())
                    }
                }
                .padding(.bottom, Theme.Spacing.xs)
                .transition(reduceMotion ? .opacity : .move(edge: .top))
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.paper)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
