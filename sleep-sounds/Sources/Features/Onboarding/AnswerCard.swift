import SwiftUI

/// One answer on the sky: a dark card with a hairline edge, an optional mark on the left, the label,
/// optional art on the right. A chosen answer gets a full white edge and a lighter fill, and its
/// trait says selected, so colour is never the only cue.
struct AnswerCard: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                leading
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(Theme.Typeface.answer)
                        .foregroundStyle(Theme.onSky)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.onSkySecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                if let art = option.art {
                    Image(decorative: art)
                        .resizable()
                        .scaledToFit()
                        .padding(5)
                        .frame(width: 40, height: 40)
                        .background(
                            LinearGradient(colors: [Theme.tile, Theme.tileDeep], startPoint: .top, endPoint: .bottom),
                            in: .rect(cornerRadius: 11)
                        )
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.answer)
            .background(isSelected ? Theme.skyCardSelected : Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.answer))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.answer)
                    .strokeBorder(isSelected ? Theme.onSky : Theme.skyStroke, lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder private var leading: some View {
        if let badge = option.badge {
            Image(decorative: badge)
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 26)
                .accessibilityHidden(true)
        } else if let gauge = option.gauge {
            AnswerGauge(fraction: gauge)
                .frame(width: 26)
        } else if let symbol = option.symbol {
            Image(systemName: symbol)
                .font(Theme.Typeface.callout)
                // Capped so it stays inside its fixed column at the largest sizes.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .foregroundStyle(Theme.onSky.opacity(0.85))
                .frame(width: 26)
                .accessibilityHidden(true)
        }
    }
}
