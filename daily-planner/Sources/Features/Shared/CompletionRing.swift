import SwiftUI

/// The round check at the end of a task row: an outline in the task color, filled with a check
/// once done. The visible ring is small; the hit area is a full 44 points.
struct CompletionRing: View {
    let isDone: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .strokeBorder(color, lineWidth: 2)
                Circle()
                    .fill(color)
                    .scaleEffect(isDone ? 1 : 0.2)
                    .opacity(isDone ? 1 : 0)
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Theme.onAccent)
                    .opacity(isDone ? 1 : 0)
            }
            .frame(width: 26, height: 26)
            .frame(width: Theme.Size.target, height: Theme.Size.target)
            .contentShape(.rect)
            .animation(Motion.check, value: isDone)
        }
        .buttonStyle(PressStyle(scale: 0.88))
        .sensoryFeedback(.success, trigger: isDone) { _, new in new }
        .accessibilityLabel(isDone ? "Completed" : "Not completed")
        .accessibilityHint("Double tap to toggle")
    }
}
