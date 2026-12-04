import SwiftUI

/// Shown in place of the offer when the App Store could not be reached: what happened and a retry.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Try again", action: retry)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}
