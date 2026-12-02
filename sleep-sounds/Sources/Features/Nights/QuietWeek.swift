import SwiftUI

/// In place of an empty chart when nothing played in the last seven nights: the moon, one line,
/// and the way back to the mixer. Same height as the chart, so the log below does not jump.
struct QuietWeek: View {
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            CrescentShape()
                .fill(Theme.accent.opacity(Theme.Tint.emptyArt))
                .frame(width: Theme.Size.quietArt, height: Theme.Size.quietArt)
                .accessibilityHidden(true)
            Text("Nothing played in the last seven nights. Start a mix tonight and it shows here.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open the mixer", action: action)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.chartHeight, alignment: .leading)
    }
}
