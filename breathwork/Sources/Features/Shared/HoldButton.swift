import SwiftUI

/// A big round button you press and hold. Reports press and release; an optional ring fills while held.
/// Used for the breath test (time the out-breath) and the "high five" commit.
struct HoldButton: View {
    let symbol: String
    let caption: String
    /// Seconds to fill the ring; nil means no ring (the breath test times freely).
    var fillSeconds: Double?
    let onPress: () -> Void
    let onRelease: () -> Void
    var onFilled: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPressed = false
    @State private var fill: CGFloat = 0
    @State private var fillTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            Circle()
                .fill(.white)
                .shadow(color: Theme.Dusk.coral.opacity(isPressed ? 0.7 : 0.35), radius: isPressed ? 30 : 18)
            if fillSeconds != nil {
                Circle()
                    .trim(from: 0, to: fill)
                    .stroke(Theme.breathGradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .padding(-10)
            }
            VStack(spacing: Theme.Spacing.xxs) {
                Image(systemName: symbol)
                    .font(.system(size: 40, weight: .regular))
                Text(caption)
                    .font(Theme.Typeface.label)
            }
            .foregroundStyle(Theme.Dusk.onLight)
        }
        .frame(width: 128, height: 128)
        .scaleEffect(isPressed && !reduceMotion ? 0.96 : 1)
        .animation(Motion.quick, value: isPressed)
        .contentShape(.circle)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isPressed else { return }
                    isPressed = true
                    onPress()
                    startFill()
                }
                .onEnded { _ in
                    isPressed = false
                    fillTask?.cancel()
                    if fill < 1 {
                        withAnimation(Motion.quick) { fill = 0 }
                    }
                    onRelease()
                }
        )
        .accessibilityElement()
        .accessibilityLabel(caption)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            onPress()
            onFilled()
            onRelease()
        }
        .sensoryFeedback(.impact(weight: .light), trigger: isPressed) { _, new in new }
    }

    private func startFill() {
        guard let fillSeconds else { return }
        withAnimation(.linear(duration: fillSeconds)) { fill = 1 }
        fillTask = Task {
            try? await Task.sleep(for: .seconds(fillSeconds))
            guard !Task.isCancelled else { return }
            onFilled()
        }
    }
}
