import SwiftUI

/// The paper before and after your first stretch.
struct FirstStretchPanel: View {
    let isDone: Bool
    let onMain: () -> Void
    let onSkip: (() -> Void)?

    var body: some View {
        PanelLayout(spacing: Theme.Spacing.xs) {
            WrittenText(text: isDone ? "That was your first stretch" : "Try one now", delay: 0.3)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text(isDone ? "A class is a few of these, one after another. Now see the plan I made for you."
                 : "One easy stretch for your neck. It takes half a minute, and you can do it in your chair. I talk you through it.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .risesIn(4)
        } buttons: {
            PrimaryButton(title: isDone ? "See my plan" : "Stretch with Noa", action: onMain)
                .risesIn(6)
            if let onSkip {
                SecondaryButton(title: "Not now", action: onSkip)
                    .risesIn(7)
            }
        }
        .multilineTextAlignment(.center)
    }
}
