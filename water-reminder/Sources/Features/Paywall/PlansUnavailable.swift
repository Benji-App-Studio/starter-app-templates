import SwiftUI

/// Shown in place of the plan rows when the App Store could not be reached: what happened, what to
/// do, and a retry. Plain on the page, between the same hairlines as the plans.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: "wifi.exclamationmark")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.symbolColumn)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Plans did not load")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Try again", action: retry)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(minHeight: Theme.Size.hit)
                    .contentShape(.rect)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.md)
    }
}
