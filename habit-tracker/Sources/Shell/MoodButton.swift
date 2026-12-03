import SwiftUI

/// The floating smiley above the tab bar: logs how the day feels. A small + badge says it adds.
struct MoodButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image("dot-smile")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.moodButton, height: Theme.Size.moodButton)
                .shadow(color: Theme.shadow, radius: 8, y: 3)
                .accessibilityHidden(true)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "plus")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: Theme.Size.checkBadge - Theme.Spacing.xxs, height: Theme.Size.checkBadge - Theme.Spacing.xxs)
                        .background(Theme.accent, in: .circle)
                        .overlay(Circle().stroke(Theme.surface, lineWidth: Theme.Line.selection))
                }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Log mood")
    }
}
