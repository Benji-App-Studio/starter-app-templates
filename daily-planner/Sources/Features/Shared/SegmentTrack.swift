import SwiftUI

/// A row of equal cells on a sunk track; the chosen one fills with `color`. With `fillsLeading`,
/// the cells before the choice take a pale wash, so a duration reads like a bar filling up.
/// At accessibility text sizes the cells wrap as separate chips instead of squeezing.
struct SegmentTrack<Option: Hashable>: View {
    let options: [Option]
    @Binding var selection: Option
    var color: Color
    var fillsLeading = false
    var isLocked: (Option) -> Bool = { _ in false }
    var onLocked: () -> Void = {}
    let title: (Option) -> String
    var accessibilityTitle: ((Option) -> String)?

    @Environment(\.dynamicTypeSize) private var typeSize
    @Namespace private var fill

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(options, id: \.self) { option in
                        ChoiceChip(title: title(option), isSelected: option == selection, color: color,
                                   locked: isLocked(option)) { pick(option) }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 0) {
                    ForEach(options, id: \.self) { option in
                        cell(option)
                    }
                }
                .padding(Theme.Spacing.xxs)
                .background(Theme.sunk, in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private func cell(_ option: Option) -> some View {
        let selected = option == selection
        let index = options.firstIndex(of: option) ?? 0
        let chosen = options.firstIndex(of: selection) ?? 0
        let washed = fillsLeading && index < chosen
        return Button { pick(option) } label: {
            HStack(spacing: 3) {
                if isLocked(option) {
                    Image(systemName: "lock.fill").font(.system(size: 9, weight: .bold))
                }
                Text(title(option))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(selected ? Theme.Typeface.subheadline.weight(.semibold) : Theme.Typeface.subheadline)
            .foregroundStyle(selected ? Theme.onAccent : washed ? Theme.secondary : Theme.muted)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: Theme.Radius.chip)
                        .fill(color)
                        .shadow(color: color.opacity(0.3), radius: 4, y: 2)
                        .matchedGeometryEffect(id: "fill", in: fill)
                } else if washed {
                    UnevenRoundedRectangle(topLeadingRadius: index == 0 ? Theme.Radius.chip : 0,
                                           bottomLeadingRadius: index == 0 ? Theme.Radius.chip : 0)
                        .fill(color.opacity(0.1))
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.95))
        .accessibilityLabel(accessibilityTitle?(option) ?? title(option))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func pick(_ option: Option) {
        if isLocked(option) { onLocked() } else { selection = option }
    }
}
