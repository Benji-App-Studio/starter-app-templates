import SwiftUI

/// Two small capsules beside a measurement field, e.g. "cm | ft".
struct UnitToggle: View {
    let options: [String]
    @Binding var selection: Int
    var section: QuizSection = .profile

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(options.indices, id: \.self) { index in
                Button(options[index]) { selection = index }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(selection == index ? .white : Theme.body)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                    .background(selection == index ? section.color : Theme.surface, in: .capsule)
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(selection == index ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.card, in: .capsule)
        .animation(Motion.quick, value: selection)
    }
}
