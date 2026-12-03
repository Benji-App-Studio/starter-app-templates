import SwiftUI

/// A horizontal ruler of sleep lengths, 6 to 10 hours in quarter hours. The tick under the centre
/// line is the value; VoiceOver adjusts it by swiping up and down.
struct GoalRuler: View {
    @Binding var minutes: Int
    @State private var position: Int?

    static let values = Array(stride(from: 360, through: 600, by: 15))
    private let spacing: CGFloat = 20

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
            .overlay {
                Capsule()
                    .fill(Theme.moon)
                    .frame(width: 3, height: Theme.Size.ruler)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: Theme.Size.ruler + Theme.Spacing.lg)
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

    private func tick(_ value: Int) -> some View {
        let isHour = value.isMultiple(of: 60)
        return VStack(spacing: Theme.Spacing.xxs) {
            Capsule()
                .fill(Theme.onSky.opacity(isHour ? 0.9 : 0.4))
                .frame(width: isHour ? 2 : 1, height: isHour ? Theme.Size.ruler * 0.7 : Theme.Size.ruler * 0.4)
            Text(isHour ? "\(value / 60)h" : " ")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onSkySecondary)
                .fixedSize()
        }
        .frame(height: Theme.Size.ruler + Theme.Spacing.lg, alignment: .bottom)
    }
}
