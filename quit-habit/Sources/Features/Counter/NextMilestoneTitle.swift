import SwiftUI

struct NextMilestoneTitle: View {
    let next: Milestone?

    var body: some View {
        Label {
            Text(next.map { "Next: \($0.title)" } ?? "Every milestone reached")
                .font(Theme.Typeface.labelStrong)
                .foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: "flag.fill")
                .font(.footnote)
                .foregroundStyle(Theme.gold)
                .accessibilityHidden(true)
        }
        .labelStyle(.titleAndIcon)
    }
}
