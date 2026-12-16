import SwiftUI

/// A small two-or-three way switch with uppercase labels: a fill track and a white sliding thumb.
/// Used for POSITIVE / NEGATIVE and Joy / Down.
struct SegmentToggle<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    var uppercase = true
    @Namespace private var thumb

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = option.value == selection
                Button { selection = option.value } label: {
                    Text(uppercase ? option.title.uppercased() : option.title)
                        .font(Theme.Typeface.tiny)
                        .tracking(uppercase ? 0.6 : 0)
                        .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.segment)
                        .background {
                            if isOn {
                                Capsule()
                                    .fill(Theme.card)
                                    .shadow(color: Theme.shadow, radius: 3, y: 1)
                                    .matchedGeometryEffect(id: "thumb", in: thumb)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs - 1)
        .background(Theme.fill, in: .capsule)
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
        .dynamicTypeSize(...Theme.Size.fixedControlType)
    }
}
