import SwiftUI

/// Shown in place of the plan keys when the App Store could not be reached: what happened, what to
/// do, and a retry. Set into the board like the keys it replaces.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .labelStyle(ChipLabelStyle())
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Button("Try again", action: retry)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accent)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.planKey, alignment: .topLeading)
        .key()
    }
}
