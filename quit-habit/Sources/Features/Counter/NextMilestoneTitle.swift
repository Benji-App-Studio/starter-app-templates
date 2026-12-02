import SwiftUI

struct NextMilestoneTitle: View {
    let next: Milestone?
    var isStarted = true

    var body: some View {
        Label {
            Text(title)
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

    private var title: String {
        guard let next else { return "Every milestone reached" }
        return isStarted ? "Next: \(next.title)" : "First marker: \(next.title)"
    }
}
