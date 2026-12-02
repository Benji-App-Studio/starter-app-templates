import SwiftUI

/// A session's shape as blocks: one block per set, grouped by exercise, like a set table seen from
/// across the gym. Blocks shrink to fit the row when a routine is long. Decorative for VoiceOver:
/// the row's text already says how many exercises and sets.
struct SetBlocks: View {
    /// One array per exercise, in order.
    let groups: [[SetBlock]]

    var body: some View {
        Canvas { context, size in
            let count = groups.reduce(0) { $0 + $1.count }
            guard count > 0 else { return }
            let gaps = Double(count - groups.count) * Theme.Size.blockGap
                + Double(max(0, groups.count - 1)) * Theme.Size.blockGroupGap
            let width = min(Theme.Size.blockWidth, max(1, (size.width - gaps) / Double(count)))
            var x = 0.0
            for (index, group) in groups.enumerated() {
                if index > 0 { x += Theme.Size.blockGroupGap - Theme.Size.blockGap }
                for block in group {
                    let rect = CGRect(x: x, y: 0, width: width, height: size.height)
                    context.fill(Path(roundedRect: rect, cornerRadius: min(width / 2, Theme.Radius.block)), with: .color(color(block)))
                    x += width + Theme.Size.blockGap
                }
            }
        }
        .frame(height: Theme.Size.blockHeight)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private func color(_ block: SetBlock) -> Color {
        switch block {
        case .planned: Theme.blockQuiet
        case .done: Theme.accent
        case .past: Theme.muted
        case .record: Theme.record
        }
    }
}
