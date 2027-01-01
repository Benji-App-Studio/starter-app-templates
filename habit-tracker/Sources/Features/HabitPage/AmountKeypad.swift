import SwiftData
import SwiftUI

/// Typing an exact amount, for goals that nobody counts one by one.
struct AmountKeypad: View {
    let habit: Habit
    let day: Day

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    /// Empty shows the amount that is there, and the first key replaces it.
    @State private var typed = ""

    private var value: Int { Int(typed) ?? habit.value(on: day) }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Text(value, format: .number)
                    .font(Theme.Typeface.poster)
                    .monospacedDigit()
                    .foregroundStyle(typed.isEmpty ? Theme.secondary : Theme.ink)
                    .contentTransition(.numericText(value: Double(value)))
                Text("of \(habit.goal.formatted()) \(habit.unit)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)
            Grid(horizontalSpacing: Theme.Spacing.xs, verticalSpacing: Theme.Spacing.xs) {
                ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                    GridRow { ForEach(row, id: \.self) { digit($0) } }
                }
                GridRow {
                    key(label: "All of it") { Text("All").font(Theme.Typeface.button) } action: { typed = String(habit.goal) }
                    digit(0)
                    key(label: "Delete") { Image(systemName: "delete.left").font(Theme.Typeface.button) } action: { typed = typed.count > 1 ? String(typed.dropLast()) : "0" }
                }
            }
            PrimaryButton(title: "Save") {
                let value = value
                dismiss()
                Task {
                    // The sheet of paper is free again before Dot rolls.
                    try? await Task.sleep(for: .milliseconds(350))
                    HabitLog.set(value, for: habit, on: day, model: model, in: context)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xs)
        .animation(Motion.quick, value: typed)
        .sensoryFeedback(.selection, trigger: typed)
        .presentationDetents([.height(440)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private func digit(_ number: Int) -> some View {
        key(label: number.formatted()) { Text(number, format: .number).font(Theme.Typeface.keypad) } action: {
            let next = typed == "0" ? "" : typed
            if next.count < 6 { typed = next + String(number) }
        }
    }

    private func key(label: String, @ViewBuilder face: () -> some View, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            face()
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.keypadKey)
                .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
