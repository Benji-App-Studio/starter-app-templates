import SwiftUI

/// The routine that has waited longest, with one button to start it.
struct UpNextPanel: View {
    let routine: Routine
    let onStart: () -> Void

    var body: some View {
        TablePanel {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Up next")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                    Text(routine.name)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                    Text(RoutineMeta.line(routine))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                PrimaryButton(title: "Start \(routine.name)", systemImage: "play.fill", action: onStart)
            }
            .padding(Theme.Spacing.md)
        }
    }
}
