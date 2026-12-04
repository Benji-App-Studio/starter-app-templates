import SwiftUI

/// One check line above the headline that changes every few seconds through `PaywallConfig.highlights`.
struct HighlightTicker: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    var body: some View {
        Label(PaywallConfig.highlights[index], systemImage: "checkmark.circle.fill")
            .font(Theme.Typeface.subheadline.weight(.semibold))
            .foregroundStyle(Theme.accentInk)
            .id(index)
            .transition(reduceMotion ? .opacity : .push(from: .bottom))
            .frame(height: 24)
            .clipped()
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: Motion.highlightHold)
                    withAnimation(Motion.step) { index = (index + 1) % PaywallConfig.highlights.count }
                }
            }
    }
}
