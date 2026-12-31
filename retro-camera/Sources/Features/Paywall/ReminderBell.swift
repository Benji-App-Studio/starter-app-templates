import SwiftUI

/// A big bell with a badge: the reminder we will send.
struct ReminderBell: View {
    var body: some View {
        Image(systemName: "bell.fill")
            .font(.system(size: 96))
            .foregroundStyle(Theme.muted.opacity(0.55))
            .overlay(alignment: .topTrailing) {
                Text("1")
                    .font(.system(size: 22, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Theme.accent, in: .circle)
                    .overlay(Circle().strokeBorder(Theme.background, lineWidth: 3))
                    .offset(x: 12, y: -8)
            }
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}
