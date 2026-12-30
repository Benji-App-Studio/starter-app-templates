import SwiftUI

/// Five rings from strongly disagree to strongly agree, all one colour: largest at the ends,
/// smallest in the middle. The chosen ring fills with a check.
struct LikertRow: View {
    let selected: Int
    let choose: (Int) -> Void

    private let sizes = [Theme.Size.likertLarge, Theme.Size.likertMid, Theme.Size.likertSmall,
                         Theme.Size.likertMid, Theme.Size.likertLarge]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { option in
                    let isOn = selected == option
                    Button { choose(option) } label: {
                        Circle()
                            .strokeBorder(Theme.accent, lineWidth: Theme.Size.likertStroke)
                            .background(Circle().fill(isOn ? Theme.accent : Theme.card))
                            .overlay {
                                if isOn {
                                    Image(systemName: "checkmark")
                                        .font(.system(.title3, weight: .bold))
                                        .foregroundStyle(Theme.onAccent)
                                        .transition(MeltTransition())
                                }
                            }
                            .frame(width: sizes[option], height: sizes[option])
                            .scaleEffect(isOn ? 1.06 : 1)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.likertLarge + 8)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(AnswerStyle.likertLabels[option])
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .reveal(option + 1)
                }
            }
            HStack {
                Text(AnswerStyle.likertLabels[0])
                Spacer()
                Text(AnswerStyle.likertLabels[4])
            }
            .font(Theme.Typeface.captionBold)
            .foregroundStyle(Theme.plum)
        }
        .animation(Motion.quick, value: selected)
    }
}
