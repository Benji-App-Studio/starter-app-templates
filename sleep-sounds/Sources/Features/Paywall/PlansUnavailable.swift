import SwiftUI

/// Shown in place of the plan capsules when the App Store could not be reached: what happened,
/// what to do, and a retry. Same shape and veil as the capsules, so the page does not jump.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onSky)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onSkySecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Try again", action: retry)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.moon)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.xxs)
        .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline)
        }
    }
}
