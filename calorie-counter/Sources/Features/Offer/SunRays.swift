import SwiftUI

/// Faint rays from the centre behind the wheel.
struct SunRays: View {
    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { index in
                Wedge(center: Double(index) * 22.5, width: 9)
                    .fill(Theme.sky.opacity(0.08))
            }
        }
        .scaleEffect(2.2)
        .accessibilityHidden(true)
    }
}
