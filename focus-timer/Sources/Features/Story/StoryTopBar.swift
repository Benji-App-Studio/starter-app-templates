import SwiftUI

/// The way back and how far the story is: a painted arrow and a line that fills with honey.
struct StoryTopBar: View {
    /// The step on show, counted from 1.
    let step: Int
    let count: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) { InkArrow(symbol: "arrowshape.left") }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Back")
            Capsule()
                .fill(Theme.cream)
                .overlay {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Theme.honey)
                            .frame(width: max(proxy.size.height, proxy.size.width * Double(step) / Double(count)))
                    }
                }
                .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                .frame(height: Theme.Size.storyLineHeight)
                .accessibilityElement()
                .accessibilityLabel("Step \(step) of \(count)")
            // As wide as the arrow, so the line sits in the middle.
            Color.clear.frame(width: Theme.Size.hit, height: Theme.Size.hit)
        }
        .padding(.horizontal, Theme.Spacing.sm)
    }
}
