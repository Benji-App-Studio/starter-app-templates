import SwiftData
import SwiftUI

/// The round button on a sheet. Its ring shows how much of the day is done; ink fills it when the day
/// is done, and a second tap takes the last step back.
struct LogButton: View {
    let habit: Habit
    let day: Day
    var size: CGFloat = Theme.Size.tileButton
    /// Always the whole day, for places that have their own plus and minus.
    var isWhole = false

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isMet: Bool { habit.isMet(on: day) }

    private var isCounted: Bool { !isWhole && HabitLog.isCounted(habit) }

    private var share: Double {
        guard habit.kind == .build else { return isMet ? 1 : 0 }
        return min(1, Double(habit.value(on: day)) / Double(max(habit.goal, 1)))
    }

    private var label: String {
        if isMet { return "Take back \(habit.name)" }
        return isCounted ? "Add one to \(habit.name)" : "Mark \(habit.name) done"
    }

    var body: some View {
        let width = size * 0.085
        Button {
            if isCounted {
                HabitLog.count(habit, on: day, model: model, in: context)
            } else {
                HabitLog.toggle(habit, on: day, model: model, in: context)
            }
        } label: {
            ZStack {
                Circle().fill(Theme.paper)
                Circle().inset(by: width / 2).stroke(Theme.sunken, lineWidth: width)
                Circle().inset(by: width / 2)
                    .trim(from: 0, to: share)
                    .stroke(habit.color.ink, style: StrokeStyle(lineWidth: width, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                glyph(isCounted ? "plus" : "checkmark", color: Theme.ink)
                ZStack {
                    Circle().fill(habit.color.ink)
                    glyph("checkmark", color: habit.color.onInk)
                }
                .modifier(InkEdge(shown: isMet ? 1 : 0))
            }
            .frame(width: size, height: size)
            .padding(4)
            .background(Theme.paper, in: .circle)
            .contentShape(.circle)
        }
        .buttonStyle(PressStyle(depth: 0.88))
        .animation(Motion.unlessReduced(.smooth(duration: 0.45), reduceMotion), value: share)
        .sensoryFeedback(trigger: habit.value(on: day)) { old, new in new > old ? .impact(weight: .medium) : .impact(weight: .light) }
        .accessibilityLabel(label)
        .accessibilityValue(habit.progressText(on: day))
    }

    private func glyph(_ symbol: String, color: Color) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.38, weight: .heavy))
            .foregroundStyle(color)
            .accessibilityHidden(true)
    }
}
