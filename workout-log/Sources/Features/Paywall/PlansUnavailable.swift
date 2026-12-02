import SwiftUI

/// Shown in the plan table when the App Store could not be reached: what happened, what to do, and
/// Try again (the redacted rows return while it runs). Same height as the two plan rows, so nothing jumps.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Label("Plans did not load", systemImage: "wifi.exclamationmark")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button("Try again", action: retry)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.md)
        .frame(minHeight: Theme.Size.row * 2 + Theme.Line.hairline)
    }
}
