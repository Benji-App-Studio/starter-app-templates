import SwiftUI

/// A 16-point starburst seal in the accent, drawn in code.
struct CancelSeal: View {
    var body: some View {
        ZStack {
            Starburst(points: 16)
                .fill(Theme.accent.gradient)
            Circle()
                .strokeBorder(.white.opacity(0.7), lineWidth: 2)
                .padding(26)
            VStack(spacing: 0) {
                Text("CANCEL").font(.system(.caption, design: .rounded).weight(.bold)).tracking(2)
                Text("ANY").font(.system(size: 40, weight: .heavy, design: .rounded))
                Text("TIME").font(.system(.title3, design: .serif))
            }
            .foregroundStyle(.white)
        }
        .frame(width: 200, height: 200)
        .accessibilityHidden(true)
    }
}
