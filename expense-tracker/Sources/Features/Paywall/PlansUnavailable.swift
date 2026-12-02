import SwiftUI

/// Shown in place of the plan lines when the App Store could not be reached: what happened, what to
/// do, and a retry. Written on the paper like any other statement line, no card.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label {
                Text("Plans did not load")
                    .foregroundStyle(Theme.ink)
            } icon: {
                Image(systemName: "wifi.exclamationmark")
                    .foregroundStyle(Theme.secondary)
            }
            .font(Theme.Typeface.headline)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: retry) {
                Text("Try again")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.sm)
    }
}
