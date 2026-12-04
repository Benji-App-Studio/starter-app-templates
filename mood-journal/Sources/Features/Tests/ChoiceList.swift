import SwiftUI

/// Written answers as radio cards.
struct ChoiceList: View {
    let options: [TestOption]
    let selected: Int
    let choose: (Int) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(Array(options.enumerated()), id: \.offset) { offset, option in
                let isOn = selected == offset
                Button { choose(offset) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: isOn ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(isOn ? Theme.plum : Theme.secondary)
                        Text(option.text)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.primaryButton)
                    .background(isOn ? Theme.plumTint : Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control).stroke(isOn ? Theme.plum : .clear, lineWidth: 2))
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selected)
    }
}
