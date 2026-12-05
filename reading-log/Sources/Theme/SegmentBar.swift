import SwiftUI

/// A full-width segmented control in the app's own look: the selected segment slides under the
/// label that was picked.
struct SegmentBar<Value: Hashable>: View {
    let options: [Value]
    let title: (Value) -> String
    @Binding var selection: Value
    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(options, id: \.self) { option in
                Button {
                    withAnimation(Motion.animation(Motion.quick, reduceMotion: reduceMotion)) { selection = option }
                } label: {
                    Text(title(option))
                        .font(Theme.Typeface.label)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(selection == option ? Theme.onAccent : Theme.muted)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: Theme.Size.tapTarget - Theme.Spacing.xs)
                        .background {
                            if selection == option {
                                Capsule().fill(Theme.accent)
                                    .matchedGeometryEffect(id: "segment", in: namespace)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.well, in: .capsule)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
