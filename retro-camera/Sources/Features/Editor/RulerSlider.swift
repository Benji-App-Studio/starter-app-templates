import SwiftUI

/// The editor's value control, like a lens ring: the number, a name tag, and a ruler that slides
/// under a fixed centre mark. Drag anywhere on the ruler; VoiceOver swipes up and down to adjust.
struct RulerSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    @State private var dragStart: Double?

    private var span: Double { range.upperBound - range.lowerBound }
    private var isSigned: Bool { range.lowerBound < 0 }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(display)
                .font(.system(.title3, weight: .semibold).monospacedDigit())
                .foregroundStyle(Theme.Darkroom.ink)
                .contentTransition(.numericText(value: value))
            Text(title)
                .font(Theme.Typeface.label.weight(.semibold))
                .foregroundStyle(Theme.Darkroom.paperInk)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, 5)
                .background(Theme.Darkroom.paper, in: .capsule)
            ruler
                .frame(height: 40)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(display)
        .accessibilityAdjustableAction { direction in
            let step = span / 40
            switch direction {
            case .increment: value = clamped(value + step)
            case .decrement: value = clamped(value - step)
            @unknown default: break
            }
        }
        .sensoryFeedback(.selection, trigger: Int((value * 20).rounded()))
    }

    private var ruler: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            Canvas { context, size in
                let mid = size.width / 2
                let position = (value - range.lowerBound) / span
                let count = 40
                for index in 0...count {
                    let t = Double(index) / Double(count)
                    let x = mid + CGFloat(t - position) * width
                    guard x >= 0, x <= size.width else { continue }
                    let isMajor = index % 5 == 0
                    let isZero = isSigned && index == count / 2
                    let height: CGFloat = isZero ? 22 : (isMajor ? 16 : 10)
                    let rect = CGRect(x: x - 0.75, y: (size.height - height) / 2, width: 1.5, height: height)
                    let color: Color = isZero ? Theme.Darkroom.accent : Theme.Darkroom.secondary.opacity(isMajor ? 0.9 : 0.5)
                    context.fill(Path(rect), with: .color(color))
                }
                let mark = CGRect(x: mid - 1.5, y: 2, width: 3, height: size.height - 4)
                context.fill(Path(roundedRect: mark, cornerRadius: 1.5), with: .color(Theme.Darkroom.ink))
            }
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let start = dragStart ?? value
                        if dragStart == nil { dragStart = value }
                        value = clamped(start - Double(drag.translation.width / width) * span)
                    }
                    .onEnded { _ in dragStart = nil }
            )
        }
    }

    private func clamped(_ number: Double) -> Double {
        min(max(number, range.lowerBound), range.upperBound)
    }

    private var display: String {
        let number = Int((value * 100).rounded())
        return isSigned && number > 0 ? "+\(number)" : "\(number)"
    }
}
