import SwiftUI

/// Written answers as white radio cards: an accent ring that fills when chosen, and the answer in
/// semibold ink, wrapping to two lines.
struct ChoiceList: View {
    let options: [TestOption]
    let selected: Int
    let choose: (Int) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs + 1) {
            ForEach(Array(options.enumerated()), id: \.offset) { offset, option in
                let isOn = selected == offset
                Button { choose(offset) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        ZStack {
                            Circle().strokeBorder(Theme.accent, lineWidth: 2.5)
                            if isOn {
                                Circle().fill(Theme.accent).padding(5)
                                    .transition(.scale)
                            }
                        }
                        .frame(width: Theme.Size.radio, height: Theme.Size.radio)
                        Text(option.text)
                            .font(.system(.subheadline, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.choiceRow)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay(RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isOn ? Theme.accent.opacity(0.5) : .clear, lineWidth: 1.5))
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .reveal(offset + 1)
            }
        }
        .animation(Motion.quick, value: selected)
    }
}
