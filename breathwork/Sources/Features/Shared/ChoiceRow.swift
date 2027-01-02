import SwiftUI

/// A few choices as chips, one of them on.
struct ChoiceRow<Option: Identifiable & Hashable>: View {
    let options: [Option]
    let title: (Option) -> String
    @Binding var selection: Option

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            ForEach(options) { option in
                let isOn = option == selection
                Button { selection = option } label: {
                    Text(title(option))
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isOn ? Theme.page : Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tap)
                        .background(isOn ? Theme.ink : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.95))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
