import SwiftUI

/// Three bars, one per question. The current question's bar is filled.
struct SegmentProgress: View {
    /// 0, 1 or 2; nil shows no bar filled.
    let current: Int?
    var count = 3

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Theme.accent : Theme.hairline)
                    .frame(height: 4)
            }
        }
        .animation(Motion.step, value: current)
        .accessibilityElement()
        .accessibilityLabel(current.map { "Question \($0 + 1) of \(count)" } ?? "")
    }
}
