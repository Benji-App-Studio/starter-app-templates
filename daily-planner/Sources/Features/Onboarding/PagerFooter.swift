import SwiftUI

/// Three dots and the round arrow under the intro pages.
struct PagerFooter: View {
    let index: Int
    let count: Int
    let onNext: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(0..<count, id: \.self) { dot in
                    Capsule()
                        .fill(dot == index ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted.opacity(0.35)))
                        .frame(width: dot == index ? 22 : 8, height: 8)
                }
            }
            .animation(Motion.fill, value: index)
            .accessibilityElement()
            .accessibilityLabel("Page \(index + 1) of \(count)")
            Spacer()
            Button(action: onNext) {
                Image(systemName: "arrow.right")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 64, height: 64)
                    .background(.tint, in: .circle)
            }
            .buttonStyle(PressStyle(scale: 0.92))
            .accessibilityLabel("Next")
        }
    }
}
