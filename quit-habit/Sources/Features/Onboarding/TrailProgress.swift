import SwiftUI

/// Onboarding progress as markers joined by a line.
struct TrailProgress: View {
    let count: Int
    let index: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<count, id: \.self) { item in
                Circle()
                    .fill(color(for: item))
                    .frame(width: Theme.Size.dot, height: Theme.Size.dot)
                if item < count - 1 {
                    Capsule()
                        .fill(item < index ? Theme.accent : Theme.sunken)
                        .frame(height: Theme.Stroke.progress)
                }
            }
        }
        .animation(Motion.step, value: index)
        .accessibilityElement()
        .accessibilityLabel("Step \(index + 1) of \(count)")
    }

    private func color(for item: Int) -> Color {
        if item < index { return Theme.accent }
        return item == index ? Theme.gold : Theme.sunken
    }
}
