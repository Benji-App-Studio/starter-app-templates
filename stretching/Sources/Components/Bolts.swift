import SwiftUI

/// Difficulty as one to four bolts, with a spoken label.
struct Bolts: View {
    let level: Int
    var total = 4

    var body: some View {
        HStack(spacing: 1) {
            ForEach(1...total, id: \.self) { index in
                Image(systemName: index <= level ? "bolt.fill" : "bolt")
                    .foregroundStyle(index <= level ? Theme.bolt : Theme.muted.opacity(0.5))
            }
        }
        .font(.caption2.weight(.bold))
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Difficulty \(level) of \(total)")
    }
}
