import SwiftUI

/// A small two- or three-way switch: a lavender capsule with the chosen option on a white pill,
/// as in the calendar's Month / Year switch. The pill slides between options.
struct PillToggle<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    @Namespace private var pill
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    withAnimation(Motion.animation(Motion.quick, reduceMotion: reduceMotion)) {
                        selection = option
                    }
                } label: {
                    Text(title(option))
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.violet : Theme.muted)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.pillToggle)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Theme.surface)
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
        .background(Theme.violetSoft, in: .capsule)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
