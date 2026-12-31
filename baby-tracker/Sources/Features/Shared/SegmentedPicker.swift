import SwiftUI

/// A two- or three-way switch: a quiet track with a white pill that slides to the choice.
struct SegmentedPicker<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    /// False sizes the switch to its words, for a row with a label beside it.
    var fillsWidth = true
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = option.value == selection
                Button {
                    selection = option.value
                } label: {
                    // Both weights are laid out, so the words keep their place when the choice moves on.
                    Text(option.title)
                        .fontWeight(.semibold)
                        .hidden()
                        .overlay {
                            Text(option.title)
                                .fontWeight(isOn ? .semibold : .regular)
                                .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                        }
                        .font(fillsWidth ? Theme.Typeface.callout : Theme.Typeface.caption)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, fillsWidth ? Theme.Spacing.xxs : Theme.Spacing.sm)
                        .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: Theme.Size.minTap - 6)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(Theme.pill)
                                    .shadow(color: Theme.ink.opacity(0.12), radius: 2, y: 1)
                                    .matchedGeometryEffect(id: "pill", in: namespace)
                                    .transition(.identity)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(3)
        .background(Theme.raised, in: .capsule)
        .animation(Motion.card, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
        // The options share one line: past this size they would be cut.
        .dynamicTypeSize(...Theme.Typeface.limit)
    }
}
