import SwiftUI

/// "+ Add Task" inside free time on the timeline.
struct AddTaskPill: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Add Task", systemImage: "plus")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(.tint)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: 32)
                .background(Theme.sunk, in: .capsule)
                .frame(minHeight: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
