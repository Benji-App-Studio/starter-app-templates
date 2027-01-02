import SwiftUI

/// Running late: turn the wheel, and everything that has not started moves down the line.
struct LateSheet: View {
    let tasks: [PlannerTask]
    let bed: Int
    let onMove: (Int) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var minutes = 15
    @State private var turn: Double = 0
    @State private var lastAngle: Double?

    private static let range = 5...180

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack {
                    Text("Running late")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    SheetCloseButton { dismiss() }
                }
                wheel
                Text(DurationText.long(minutes))
                    .font(Theme.Typeface.display.monospacedDigit())
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(minutes)))
                Text(summary)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: tasks.count == 1 ? "Move 1 thing" : "Move \(tasks.count) things") {
                onMove(minutes)
                dismiss()
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .presentationDetents([.fraction(0.66), .large])
        .sensoryFeedback(.selection, trigger: minutes)
    }

    private var wheel: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            var rope = Path()
            rope.move(to: CGPoint(x: 0, y: center.y - 62))
            rope.addLine(to: CGPoint(x: size.width, y: center.y - 62))
            context.rope(rope, travel: turn * 62)
            context.pulley(at: center, radius: 66, turn: Angle(radians: turn))
        }
        .frame(height: 150)
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 2)
                .onChanged { drag in
                    // The canvas is as wide as the sheet; its middle is the axle.
                    let angle = atan2(drag.location.y - 75, drag.location.x - width / 2)
                    if let lastAngle {
                        let step = atan2(sin(angle - lastAngle), cos(angle - lastAngle))
                        turn(by: step)
                    }
                    lastAngle = angle
                }
                .onEnded { _ in lastAngle = nil }
        )
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .accessibilityElement()
        .accessibilityLabel("Wheel")
        .accessibilityValue(DurationText.long(minutes))
        .accessibilityAdjustableAction { direction in
            set(minutes + (direction == .increment ? 5 : -5))
        }
        .overlay(alignment: .leading) { step("minus", "Less", -5) }
        .overlay(alignment: .trailing) { step("plus", "More", 5) }
    }

    @State private var width: CGFloat = 0
    /// Minutes as turned, before they snap to five.
    @State private var exact = 15.0

    /// One full turn is one hour.
    private func turn(by step: Double) {
        let next = min(max(exact + step / (2 * .pi) * 60, Double(Self.range.lowerBound)), Double(Self.range.upperBound))
        turn += (next - exact) / 60 * 2 * .pi
        exact = next
        let snapped = Int((next / 5).rounded()) * 5
        if snapped != minutes { withAnimation(Motion.quick) { minutes = snapped } }
    }

    private func set(_ value: Int) {
        let next = min(max(value, Self.range.lowerBound), Self.range.upperBound)
        withAnimation(Motion.step) {
            turn += Double(next - minutes) / 60 * 2 * .pi
            minutes = next
            exact = Double(next)
        }
    }

    private func step(_ symbol: String, _ label: String, _ change: Int) -> some View {
        Button { set(minutes + change) } label: {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: 48, height: 48)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle(scale: 0.92))
        .accessibilityLabel(label)
    }

    private var summary: String {
        let last = (tasks.map(\.endMinute).max() ?? 0) + minutes
        let end = "The last one then ends at \(TimeText.clock(last))."
        return last > bed ? "\(end) That is after bedtime." : end
    }
}
