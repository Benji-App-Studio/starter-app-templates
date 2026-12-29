import SwiftUI

/// One choice under the timer device: what it is, and where it stands now. Filled when it is on.
struct SetupOption<Mark: View>: View {
    let title: String
    let value: String
    var isOn = false
    let action: () -> Void
    @ViewBuilder var mark: Mark

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous)
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                mark
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: Theme.Size.tagDot * 2)
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Theme.Typeface.aside)
                    Text(value)
                        .font(Theme.Typeface.label)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Typeface.fit)
                        .contentTransition(.opacity)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(isOn ? Theme.ink : Theme.onColor)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.option)
            .background(shape.fill(isOn ? Theme.sage : Theme.nightVeil))
            .overlay(shape.strokeBorder(isOn ? Theme.ink : Theme.nightLine, lineWidth: Theme.Stroke.thin))
            .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(title.capitalized)
        .accessibilityValue(value.capitalized)
    }
}
