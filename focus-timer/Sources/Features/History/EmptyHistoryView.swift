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
                DialView(minutes: 0) {
                    EmptyView()
                }
                .frame(width: Theme.Size.emptyDial, height: Theme.Size.emptyDial)
                .accessibilityHidden(true)
            }
        } description: {
            Text("Finish one session and it shows up here, with your day and week totals.")
                .foregroundStyle(Theme.secondary)
        } actions: {
            TextAction(title: "Set the dial", action: onSetDial)
        }
    }
}
