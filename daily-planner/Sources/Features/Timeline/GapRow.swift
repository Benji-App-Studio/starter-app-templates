import SwiftUI

/// Free time between two tasks, with a nudge to fill it.
struct GapRow: View {
    let start: Int
    let end: Int
    let onAdd: () -> Void

    var body: some View {
        let minutes = end - start
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            Color.clear.frame(width: Theme.Size.timeColumn)
            DashedConnector()
                .frame(height: minutes >= 30 ? 64 : 36)
            if minutes >= 30 {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("A window: \(DurationText.gap(minutes)) of potential.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                        .animation(Motion.quick, value: minutes)
                    AddTaskPill(action: onAdd)
                }
            } else {
                Text("A well-spent interval.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
        }
    }
}
