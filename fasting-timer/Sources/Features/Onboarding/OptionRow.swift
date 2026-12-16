import SwiftUI

/// One answer: a small picture, the title, an optional subtitle or tally, and, on multi-choice
/// questions, a dot that turns into a check. Selected rows take the accent wash and border.
/// Single-choice rows carry no mark: the wash and border say it.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    var allowsMany = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if !typeSize.isAccessibilitySize { art }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.title)
                        .font(Theme.Typeface.option)
                        .foregroundStyle(Theme.ink)
                    if let subtitle = option.subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    if let tally = option.tally {
                        HStack(spacing: Theme.Spacing.xxs) {
                            ForEach(0..<tally.count, id: \.self) { _ in
                                Image(decorative: "icon-\(tally.icon)")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: Theme.Size.tallyArt, height: Theme.Size.tallyArt)
                            }
                        }
                        .padding(.top, Theme.Spacing.xxs)
                        .accessibilityHidden(true)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if allowsMany { MultiMark(isOn: isSelected) }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var art: some View {
        if let bars = option.bars {
            LevelBars(level: bars.level, count: bars.count)
        } else if let icon = option.icon {
            Image(decorative: "icon-\(icon)")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.optionArt, height: Theme.Size.optionArt)
                .accessibilityHidden(true)
        }
    }
}
