import SwiftUI

/// The program's days as numbered circles, eight to a row: filled when done, plum when next, a thin
/// outline otherwise. Each opens its class.
struct DayGrid: View {
    let program: StretchProgram
    let completed: Set<Int>
    let isOpen: Bool

    private var next: Int? { program.days.first { !completed.contains($0.number) }?.number }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 8),
                  spacing: Theme.Spacing.xs) {
            ForEach(program.days, id: \.number) { day in
                let done = completed.contains(day.number)
                NavigationLink(value: DayRoute(programID: program.id, day: day.number)) {
                    Text("\(day.number)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                        .foregroundStyle(done ? Theme.onAccent : day.number == next ? Theme.accent : Theme.secondary)
                        .frame(maxWidth: Theme.Size.dayCircle, maxHeight: Theme.Size.dayCircle)
                        .aspectRatio(1, contentMode: .fit)
                        .background(done ? Theme.accent : Theme.surface, in: .circle)
                        .overlay {
                            Circle().strokeBorder(done ? .clear : day.number == next ? Theme.accent : Theme.outline,
                                                  lineWidth: day.number == next ? Theme.Stroke.selected : 1)
                        }
                        .animation(Motion.quick, value: done)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Day \(day.number), \(day.stretchClass?.title ?? "")\(done ? ", done" : "")")
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
