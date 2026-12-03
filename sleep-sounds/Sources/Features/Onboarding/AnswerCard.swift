import SwiftUI

/// One answer on the sky: symbol, label and detail, optional art on the right. Selected answers
/// get a solid white edge and, on multi-select, a filled check, so colour is never the only cue.
struct AnswerCard: View {
    let option: OnboardingOption
    let isSelected: Bool
    var showsCheck = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol = option.symbol {
                    Image(systemName: symbol)
                        .font(Theme.Typeface.headline)
                        // Capped so it stays inside its fixed column at the largest sizes.
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .foregroundStyle(Theme.moon)
                        .frame(width: Theme.Size.symbolColumn)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(option.label)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onSky)
                    if let detail = option.detail {
                        Text(detail)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.onSkySecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                if let art = option.art {
                    Image(decorative: art)
                        .resizable()
                        .scaledToFit()
                        .padding(Theme.Spacing.xxs)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.onSky.opacity(0.85), in: .rect(cornerRadius: Theme.Radius.control))
                        .accessibilityHidden(true)
                }
                if showsCheck {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isSelected ? Theme.moon : Theme.skyStroke)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(isSelected ? Theme.onSky.opacity(0.16) : Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.onSky : Theme.skyStroke, lineWidth: isSelected ? 2 : Theme.Stroke.hairline)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
