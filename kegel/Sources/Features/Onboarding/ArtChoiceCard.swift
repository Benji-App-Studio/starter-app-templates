import SwiftUI

/// An answer shown as a picture: the age busts and the body types.
struct ArtChoiceCard: View {
    let option: OnboardingOption
    let isSelected: Bool
    let artHeight: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                ArtPlate(name: option.art ?? "", height: artHeight, radius: 0)
                Text(option.label)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(isSelected ? Theme.accent : Theme.surface)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.row))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.row)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline,
                                  lineWidth: isSelected ? Theme.Stroke.selected : Theme.Stroke.hairline)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityLabel(option.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
