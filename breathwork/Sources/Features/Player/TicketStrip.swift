import SwiftUI

/// The ticket of this session while it runs: a strip of card that gets a hole for each breath. A long
/// session has more breaths than there is room for; then a hole stands for a few of them.
struct TicketStrip: View {
    let done: Int
    let total: Int

    var body: some View {
        let holes = min(total, 24)
        let punched = total == 0 ? 0 : done * holes / total
        HStack(spacing: 0) {
            ForEach(0..<holes, id: \.self) { index in
                Capsule()
                    .fill(index < punched ? Theme.hole : Theme.cardEdge.opacity(0.45))
                    .frame(width: 5, height: index < punched ? 16 : 5)
                    .frame(maxWidth: .infinity)
            }
        }
        .animation(Motion.quick, value: punched)
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(height: 30)
        .background(Theme.card, in: .rect(cornerRadius: 6))
        .accessibilityElement()
        .accessibilityLabel("Breath \(min(done + 1, total)) of \(total)")
    }
}
