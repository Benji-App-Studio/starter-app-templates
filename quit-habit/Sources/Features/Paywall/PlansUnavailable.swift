import SwiftUI

/// Shown in place of the plan rows when the App Store could not be reached: what happened, what to
/// do, and a retry. A flat row in the same frame as a plan, so it reads as part of the list.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: "wifi.exclamationmark")
                .font(.body)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.symbol)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Plans did not load")
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Try again", action: retry)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.accentInk)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
        }
    }
}
