import SwiftUI

/// A task's symbol in a filled shape of its color. The timeline stretches it with the duration.
struct TaskIcon: View {
    let symbol: String
    let color: Color
    var height: CGFloat = Theme.Size.capsule
    var isDone = false

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.Size.capsule / 2)
            .fill(isDone ? color.opacity(0.45) : color)
            .frame(width: Theme.Size.capsule, height: max(height, Theme.Size.capsule))
            .overlay(alignment: .top) {
                Image(systemName: symbol)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(height: Theme.Size.capsule)
            }
            .accessibilityHidden(true)
    }
}
