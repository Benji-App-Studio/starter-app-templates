import SwiftUI

/// A word stamped on a card at an angle. At strength 0 the stamp is still in the air.
struct InkStamp: View {
    let text: String
    let color: Color
    let angle: Double
    let strength: Double

    var body: some View {
        Text(text)
            .font(Theme.Typeface.cover(30))
            .foregroundStyle(color)
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xxs)
            .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(color, lineWidth: 3.5) }
            .fixedSize()
            .rotationEffect(.degrees(angle))
            .scaleEffect(1.7 - 0.7 * strength)
            .opacity(strength)
            .accessibilityHidden(true)
    }
}

extension InkStamp {
    init(grade: Grade, strength: Double) {
        self.init(text: grade == .gotIt ? "Got it" : "Not quite", color: grade == .gotIt ? Theme.success : Theme.warning,
                  angle: grade == .gotIt ? -11 : 11, strength: strength)
    }
}
