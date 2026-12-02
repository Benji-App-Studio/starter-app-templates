import SwiftUI

/// Shown in place of the plan rows when the App Store could not be reached: what happened, what to
/// do, and a retry. Plain, like the rows it stands in for.
struct PlansUnavailable: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            TextAction(title: "Try again", systemImage: "arrow.clockwise", action: onRetry)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
        }
    }
}
