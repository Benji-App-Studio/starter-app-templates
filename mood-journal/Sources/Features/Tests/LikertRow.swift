import SwiftUI

/// Five circles from strongly disagree to strongly agree: large at the ends, small in the middle.
struct LikertRow: View {
    let selected: Int
    let choose: (Int) -> Void

    private let sizes = [Theme.Size.likertLarge, 48, Theme.Size.likertSmall, 48, Theme.Size.likertLarge]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { option in
                    let color = option < 2 ? Theme.plum : option > 2 ? Theme.accent : Theme.secondary
                    Button { choose(option) } label: {
                        Circle()
                            .strokeBorder(color, lineWidth: 2.5)
                            .background(Circle().fill(selected == option ? color : .clear))
                            .overlay {
                                if selected == option {
                                    Image(systemName: "checkmark")
                                        .font(.system(.callout, weight: .bold))
                                        .foregroundStyle(Theme.onAccent)
                                }
                            }
                            .frame(width: sizes[option], height: sizes[option])
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.likertLarge + 8)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(AnswerStyle.likertLabels[option])
                    .accessibilityAddTraits(selected == option ? .isSelected : [])
                }
            }
            HStack {
                Text(AnswerStyle.likertLabels[0])
                Spacer()
                Text(AnswerStyle.likertLabels[4])
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
        }
        .animation(Motion.quick, value: selected)
    }
}
