import SwiftUI

/// The answers of one question, each on its own piece of paper.
struct OnboardingChoices<Option: Identifiable>: View {
    let options: [Option]
    let title: (Option) -> String
    var isMultiple = false
    let isSelected: (Option) -> Bool
    let choose: (Option) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ForEach(options) { option in
                let isOn = isSelected(option)
                Button { choose(option) } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(title(option))
                            .font(Theme.Typeface.name)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        ChoiceMark(isOn: isOn, isSquare: isMultiple)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(isOn ? Theme.ink : .clear, lineWidth: Theme.Line.selection)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .sensoryFeedback(.selection, trigger: isOn)
            }
        }
        .animation(Motion.quick, value: options.filter(isSelected).count)
    }
}

/// A dot of ink in a ring (one answer) or in a soft square (more than one).
struct ChoiceMark: View {
    let isOn: Bool
    var isSquare = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: isSquare ? 7 : 12)
        ZStack {
            shape.strokeBorder(isOn ? Theme.ink : Theme.ghost, lineWidth: 2)
            shape.fill(Theme.ink).padding(5).opacity(isOn ? 1 : 0)
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}
