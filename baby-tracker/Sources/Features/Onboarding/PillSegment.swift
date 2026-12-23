import SwiftUI

/// A small grey track with a white pill on the chosen option ("Boy  Girl  Not sure"), sized to its labels.
struct PillSegment<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = option.value == selection
                Button {
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(Theme.Typeface.caption.weight(isOn ? .medium : .regular))
                        .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                        .lineLimit(1)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: 32)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(Theme.surface)
                                    .shadow(color: Theme.ink.opacity(0.08), radius: 2, y: 1)
                                    .matchedGeometryEffect(id: "pill", in: namespace)
                            }
                        }
                        .frame(minHeight: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(.horizontal, 3)
        .background(Theme.raised, in: .capsule.inset(by: 6))
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
