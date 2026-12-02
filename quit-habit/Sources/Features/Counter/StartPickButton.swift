import SwiftUI

struct StartPickButton: View {
    let pick: StartPick
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(pick.label)
                .font(Theme.Typeface.label)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.label)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                .background(isSelected ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isSelected ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { _, new in new }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
