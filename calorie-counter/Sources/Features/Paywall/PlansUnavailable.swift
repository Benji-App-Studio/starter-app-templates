import SwiftUI

/// Shown in place of the plan lines when the App Store could not be reached: what happened, what to
/// do, and a retry. Printed like the rest of the label, a ruled line rather than a card.
struct PlansUnavailable: View {
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label("Plans did not load", systemImage: "wifi.exclamationmark")
                .font(Theme.Typeface.headline.weight(.heavy))
                .foregroundStyle(Theme.ink)
            Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            TextLink(title: "Try again", underlined: true, action: retry)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .bottom) {
            LabelRule(color: Theme.hairline)
        }
    }
}
