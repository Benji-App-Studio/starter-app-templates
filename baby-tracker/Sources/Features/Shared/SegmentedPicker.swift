import SwiftUI

/// A pill-shaped two- or three-way switch with a sliding selection, used across forms, History and Trends.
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
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background {
                            if isOn {
                                Capsule().fill(Theme.accent).matchedGeometryEffect(id: "pill", in: namespace)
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
