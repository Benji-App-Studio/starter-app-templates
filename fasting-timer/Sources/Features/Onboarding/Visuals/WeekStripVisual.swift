import SwiftUI

/// Seven day dots filling one after another.
struct WeekStripVisual: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = 0
    private let days = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Mascot(pose: .star, size: Theme.Size.stepArt)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(days.indices, id: \.self) { index in
                    VStack(spacing: Theme.Spacing.xs) {
                        Circle()
                            .fill(index < filled ? Theme.success : Theme.track)
                            .overlay {
                                Image(systemName: "checkmark")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Theme.onAccent)
                                    .opacity(index < filled ? 1 : 0)
                            }
                            .frame(width: 36, height: 36)
                        Text(days[index]).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .card()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("A week with every day checked")
        }
        .task {
            if reduceMotion { filled = days.count; return }
            for index in 1...days.count {
                try? await Task.sleep(for: .milliseconds(160))
                withAnimation(Motion.quick) { filled = index }
            }
        }
    }
}
