import SwiftUI

/// The kinds that share a tile ("Breastfeed, Bottle, Combo, Solids"), at the top of a new entry. The field
/// slides to the chosen one.
struct KindSwitch: View {
    let kinds: [LogKind]
    let selection: LogKind
    let select: (LogKind) -> Void
    @Environment(\.isEnabled) private var isEnabled
    @Namespace private var field

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(kinds) { kind in
                let isOn = kind == selection
                Button { select(kind) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        ArtIcon(name: kind.icon, size: 34)
                        Text(kind.shortTitle)
                            .font(Theme.Typeface.caption.weight(isOn ? .semibold : .regular))
                            .foregroundStyle(isOn ? Theme.ink : Theme.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(maxWidth: .infinity)
                    .background {
                        if isOn {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .fill(kind.tint)
                                .matchedGeometryEffect(id: "field", in: field)
                                .transition(.identity)
                        }
                    }
                    .opacity(isOn || isEnabled ? 1 : 0.35)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(kind.title)
                .accessibilityAddTraits(isOn ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.card, value: selection)
        .animation(Motion.quick, value: isEnabled)
        .sensoryFeedback(.selection, trigger: selection)
        .dynamicTypeSize(...Theme.Typeface.limit)
    }
}
