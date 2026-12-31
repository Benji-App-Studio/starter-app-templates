import SwiftUI

/// Two or three options in a rounded track; the selected one is an accent pill that slides
/// ("Tracker · My Plan", "kg · lbs", "Days per week · Specific days").
struct PillSegment<Value: Hashable>: View {
    let items: [(value: Value, title: String)]
    @Binding var selection: Value
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.value) { item in
                let isOn = item.value == selection
                Button {
                    selection = item.value
                } label: {
                    Text(item.title)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.label)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(Theme.accent)
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.raised, in: .capsule)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .animation(Motion.step, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
