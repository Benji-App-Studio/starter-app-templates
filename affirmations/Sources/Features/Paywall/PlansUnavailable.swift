import SwiftUI

/// Shown when the App Store could not be reached: says what to do and offers a retry.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            Button(action: retry) {
                Text("Try again")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
