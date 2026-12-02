import SwiftUI

/// Shown in place of the plans when the App Store could not be reached: what happened, what to do,
/// and a retry. Set on the same faint lifted patch as the plan rows, so it reads as part of the page.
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
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.lifted.opacity(Theme.Opacity.writing), in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Size.hairline)
        }
    }
}
