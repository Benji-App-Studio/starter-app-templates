import SwiftUI

/// The segmented bar at the top of a tip story, with a check at the end.
struct StoryProgress: View {
    let count: Int
    let index: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<count, id: \.self) { segment in
                Capsule()
                    .fill(segment <= index ? Color(light: 0x13253F, dark: 0x13253F) : Color.white.opacity(0.7))
                    .frame(height: 4)
            }
            Image(systemName: "checkmark")
                .font(.system(size: 10, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(index >= count ? Color(light: 0x13253F, dark: 0x13253F) : Color.white.opacity(0.7), in: .circle)
        }
        .animation(Motion.quick, value: index)
        .accessibilityElement()
        .accessibilityLabel("Page \(min(index + 1, count)) of \(count)")
    }
}
