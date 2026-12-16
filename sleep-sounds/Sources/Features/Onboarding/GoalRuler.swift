import SwiftUI

/// A horizontal ruler of sleep lengths, 6 to 10 hours in quarter hours. Hour numbers float above
/// their ticks; the round bubble in the centre shows the value and its line drops through the
/// ticks. VoiceOver adjusts it by swiping up and down.
struct GoalRuler: View {
    @Binding var minutes: Int
    @State private var position: Int?

    static let values = Array(stride(from: 360, through: 600, by: 15))
    private let spacing: CGFloat = 18
    private let bubble: CGFloat = 92
    private let tickHeight: CGFloat = 64

    var body: some View {
        GeometryReader { proxy in
            ScrollView(.horizontal) {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Self.values, id: \.self) { value in
                        tick(value)
                            .frame(width: spacing)
                            .id(value)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .safeAreaPadding(.horizontal, max(0, proxy.size.width / 2 - spacing / 2))
            .scrollPosition(id: $position, anchor: .center)
            .overlay(alignment: .top) { marker.allowsHitTesting(false) }
        }
        .frame(height: bubble + Theme.Spacing.lg + tickHeight)
        // Fixed geometry: the numbers stop growing so the bubble always covers the middle one.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onAppear { position = minutes }
        .onChange(of: position) { _, new in
            if let new { minutes = new }
        }
        .sensoryFeedback(.selection, trigger: minutes)
        .accessibilityElement()
        .accessibilityLabel("Sleep goal")
        .accessibilityValue(NightFormat.goal(minutes))
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 15 : -15
            let next = min(600, max(360, minutes + step))
            minutes = next
            position = next
        }
    }

    /// The bubble with the value, and the line under it through the ticks.
    private var marker: some View {
        VStack(spacing: 0) {
            Text(NightFormat.goalCompact(minutes))
                .font(Theme.Typeface.hero.monospacedDigit())
                .foregroundStyle(Theme.onSky)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: minutes)
                .frame(width: bubble, height: bubble)
                .background(Theme.skyTop, in: .circle)
                .overlay { Circle().strokeBorder(Theme.onSky, lineWidth: 2.5) }
            Rectangle()
                .fill(Theme.onSky)
                .frame(width: 2.5, height: Theme.Spacing.lg + tickHeight)
        }
    }

    private func tick(_ value: Int) -> some View {
        let isHour = value.isMultiple(of: 60)
        return VStack(spacing: Theme.Spacing.lg) {
            Text(isHour ? "\(value / 60)" : " ")
                .font(Theme.Typeface.rulerNumber)
                .foregroundStyle(Theme.onSky.opacity(0.55))
                .fixedSize()
                .frame(height: bubble)
            Rectangle()
                .fill(Theme.onSky.opacity(isHour ? 0.6 : 0.3))
                .frame(width: Theme.Stroke.hairline, height: tickHeight)
        }
    }
}
