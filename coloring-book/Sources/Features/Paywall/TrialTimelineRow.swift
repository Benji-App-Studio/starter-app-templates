import SwiftUI

/// One line of the trial timeline: when on the left, what happens on the right.
struct TrialTimelineRow: View {
    let when: String
    let what: String

    var body: some View {
        HStack {
            Text(when)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
            Spacer(minLength: Theme.Spacing.sm)
            Text(what)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.primaryButton)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.chip))
        .accessibilityElement(children: .combine)
    }
}
