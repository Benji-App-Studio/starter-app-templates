import SwiftUI

/// In the week chart's place on a new week, before any session: a small dial at zero, one sentence
/// and the next step, so it reads as a fresh week rather than a broken chart.
struct EmptyWeekNote: View {
    let onSetDial: () -> Void

    var body: some View {
        AdaptiveStack(rowSpacing: Theme.Spacing.md, columnSpacing: Theme.Spacing.sm) {
            MiniDial(minutes: 0, size: Theme.Size.emptyWeekDial)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("A new week. Your first session starts the bars.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                TextAction(title: "Set the dial", action: onSetDial)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
