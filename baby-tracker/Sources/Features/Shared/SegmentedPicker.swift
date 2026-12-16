import SwiftUI

/// A two- or three-way switch: a quiet track with a white pill that slides to the choice, used across forms,
/// History and Trends.
struct SegmentedPicker<Value: Hashable>: View {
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
                        .font(Theme.Typeface.callout.weight(isOn ? .semibold : .regular))
                        .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(Theme.surface)
                                    .shadow(color: Theme.ink.opacity(0.12), radius: 2, y: 1)
                                    .matchedGeometryEffect(id: "pill", in: namespace)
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
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
