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
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Label {
                        Text("A window: \(Text(DurationText.gap(minutes)).fontWeight(.semibold).foregroundStyle(.tint)) of potential.")
                    } icon: {
                        Image(systemName: "clock")
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: minutes)
                    AddTaskPill(action: onAdd)
                }
            } else {
                Label("A well-spent interval.", systemImage: "cup.and.saucer")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
        }
    }
}
