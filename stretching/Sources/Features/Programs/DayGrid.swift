import SwiftUI

/// The program's days as numbered circles: filled when done, outlined when next. Each opens its class.
struct DayGrid: View {
    let program: StretchProgram
    let completed: Set<Int>
    let isOpen: Bool

    private var next: Int? { program.days.first { !completed.contains($0.number) }?.number }

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: Theme.Size.dayCircle + 4), spacing: Theme.Spacing.xs)],
                  spacing: Theme.Spacing.xs) {
            ForEach(program.days, id: \.number) { day in
                let done = completed.contains(day.number)
                NavigationLink(value: DayRoute(programID: program.id, day: day.number)) {
                    Text("\(day.number)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(done ? Theme.onAccent : Theme.ink)
                        .frame(width: Theme.Size.dayCircle + 4, height: Theme.Size.dayCircle + 4)
                        .background(done ? Theme.accent : Theme.well, in: .circle)
                        .overlay {
                            Circle().strokeBorder(day.number == next ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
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
