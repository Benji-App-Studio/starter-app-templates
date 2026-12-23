import SwiftUI

/// The segmented control used across the app: a soft capsule track with a white pill under the
/// selected segment that slides between segments (crossfades under Reduce Motion). Each segment is
/// a button with the selected trait, so VoiceOver reads it like the system control.
struct PillSegments<Value: Hashable>: View {
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    @Namespace private var pill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(reduceMotion ? nil : Motion.quick) { selection = option }
                } label: {
                    Text(title(option))
                        .font(Theme.Typeface.segment)
                        .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.segment - Theme.Spacing.xxs * 2)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Theme.surface)
                                    .shadow(color: Theme.shadow, radius: 2, y: 1)
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .frame(minHeight: Theme.Size.segment)
        .background(Theme.track, in: .capsule)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
