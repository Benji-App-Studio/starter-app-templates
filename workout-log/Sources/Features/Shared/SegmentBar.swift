import SwiftUI

/// Text tabs with a sliding underline ("Your Rank · Bodygraph · Calculator").
struct SegmentBar<Value: Hashable>: View {
    let items: [(value: Value, title: String)]
    @Binding var selection: Value
    @Namespace private var underline

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.value) { item in
                let isOn = item.value == selection
                Button {
                    selection = item.value
                } label: {
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(item.title)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(isOn ? Theme.accent : Theme.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(Theme.Fit.label)
                        ZStack {
                            Capsule().fill(.clear).frame(height: 3)
                            if isOn {
                                Capsule()
                                    .fill(Theme.accent)
                                    .frame(height: 3)
                                    .matchedGeometryEffect(id: "underline", in: underline)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.hairline).frame(height: Theme.Line.hairline)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .animation(Motion.step, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
