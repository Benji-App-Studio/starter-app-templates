import SwiftUI

/// A quarter-hour wheel: rows scroll under a fixed pill in the task color, and the row in the pill
/// is the choice. Used by the task sheet and the wake, bed and task-time onboarding steps.
struct TimeWheel: View {
    @Binding var minute: Int
    var range: ClosedRange<Int> = 0...(23 * 60 + 45)
    /// When set, the chosen row reads as a range: "7:00–7:15 PM".
    var duration: Int = 0
    var color: Color
    var symbol: String?
    /// Text color for rows outside the pill.
    var idle: Color = Theme.muted
    /// Text on the pill: white by default, ink on the white night pill.
    var selectedText: Color = Theme.onAccent
    var rows = 5
    /// Up and down arrows above and below, as on the onboarding steps; each moves a quarter hour.
    var showsArrows = false
    /// The pill and rows are this wide, centered; the reference keeps the wheel narrow.
    var width: CGFloat = 240

    @State private var position: Int?

    private var steps: [Int] { Array(stride(from: range.lowerBound, through: range.upperBound, by: 15)) }
    private var height: CGFloat { Theme.Size.wheelRow * CGFloat(rows) }

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            if showsArrows { arrow("arrow.up", by: -15) }
            wheel
            if showsArrows { arrow("arrow.down", by: 15) }
        }
    }

    private func arrow(_ symbol: String, by step: Int) -> some View {
        Button {
            withAnimation(Motion.step) {
                minute = min(max(minute + step, range.lowerBound), range.upperBound)
            }
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.medium))
                .foregroundStyle(idle)
                .frame(width: Theme.Size.target, height: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityHidden(true)
    }

    private var wheel: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Radius.chip)
                .fill(color)
                .frame(width: width, height: Theme.Size.wheelRow + 4)
                .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
                .animation(Motion.quick, value: color)
            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(steps, id: \.self) { value in
                        row(value, selected: value == (position ?? minute))
                            .id(value)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.vertical, (height - Theme.Size.wheelRow) / 2, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $position, anchor: .center)
            .scrollIndicators(.hidden)
            .mask(
                LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3),
                                       .init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            )
        }
        .frame(maxWidth: width + 40)
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .onAppear { position = snapped(minute) }
        .onChange(of: position) { _, new in
            if let new, new != minute { minute = new }
        }
        .onChange(of: minute) { _, new in
            if position != new { withAnimation(Motion.step) { position = snapped(new) } }
        }
        .sensoryFeedback(.selection, trigger: position)
        .accessibilityElement()
        .accessibilityLabel("Time")
        .accessibilityValue(TimeText.clock(minute))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: minute = min(minute + 15, range.upperBound)
            case .decrement: minute = max(minute - 15, range.lowerBound)
            @unknown default: break
            }
        }
    }

    private func row(_ value: Int, selected: Bool) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            if selected, let symbol {
                Image(systemName: symbol)
            }
            Text(selected && duration > 0 ? TimeText.span(value, value + duration)
                                          : TimeText.clock(value))
                .monospacedDigit()
        }
        .font(selected ? Theme.Typeface.title3.weight(.semibold) : Theme.Typeface.body)
        .foregroundStyle(selected ? selectedText : idle)
        .frame(maxWidth: .infinity)
        .frame(height: Theme.Size.wheelRow)
        .contentShape(.rect)
        .onTapGesture { withAnimation(Motion.step) { position = value } }
    }

    private func snapped(_ value: Int) -> Int {
        let clamped = min(max(value, range.lowerBound), range.upperBound)
        return range.lowerBound + ((clamped - range.lowerBound) / 15) * 15
    }
}
