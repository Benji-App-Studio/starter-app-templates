import SwiftUI

/// Before the first finished fast: one drawing, one sentence, one action.
struct EmptyHistory: View {
    let hasRunningFast: Bool
    let onLog: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(hasRunningFast ? "Your first fast is running" : "No fasts yet")
                    .font(Theme.Typeface.ratio)
                    .foregroundStyle(Theme.ink)
            } icon: {
                EmptyArt()
            }
        } description: {
            Text(hasRunningFast
                 ? "It lands here when you end it. Fasts from before the app can be logged too."
                 : "Hold to start one on the timer, or log a fast you already did.")
                .foregroundStyle(Theme.muted)
        } actions: {
            Button("Log a past fast", action: onLog)
                .buttonStyle(.glass)
        }
    }
}
