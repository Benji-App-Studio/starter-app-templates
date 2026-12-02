import SwiftUI

/// Nothing saved yet: a small dial at zero, one sentence, one action.
struct EmptyHistoryView: View {
    let onSetDial: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label {
                Text("Nothing saved yet")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
            } icon: {
                DialView(minutes: 0, accessibilityText: "An empty dial") {
                    EmptyView()
                }
                .frame(width: Theme.Size.emptyDial, height: Theme.Size.emptyDial)
            }
        } description: {
            Text("Finish one session and it shows up here, with your day and week totals.")
                .foregroundStyle(Theme.secondary)
        } actions: {
            Button("Set the dial", action: onSetDial)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.hit)
        }
    }
}
