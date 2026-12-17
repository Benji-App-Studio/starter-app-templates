import SwiftUI

/// A row of square chips for a small set of choices (frames, crops, light).
struct OptionChipsPanel<Option: Hashable & Identifiable>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    let symbol: (Option) -> String?
    let isLocked: (Option) -> Bool
    /// Called when the chosen option is tapped again (the light tool opens its amount).
    var onReselect: ((Option) -> Void)?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(options) { option in
                    let isOn = option == selection
                    Button {
                        if option == selection { onReselect?(option) } else { selection = option }
                    } label: {
                        VStack(spacing: Theme.Spacing.xxs) {
                            Group {
                                if let name = symbol(option) {
                                    Image(systemName: name).font(.title3)
                                } else {
                                    Text(title(option)).font(Theme.Typeface.callout.weight(.semibold))
                                }
                            }
                            .frame(width: 60, height: 52)
                            .background(Theme.Darkroom.control, in: .rect(cornerRadius: Theme.Radius.control))
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.control)
                                    .strokeBorder(isOn ? Theme.Darkroom.paper : .clear, lineWidth: 2)
                            )
                            .overlay(alignment: .topTrailing) {
                                if isLocked(option) { ProBadge().offset(x: 4, y: -4) }
                            }
                            if symbol(option) != nil {
                                Text(title(option)).font(Theme.Typeface.label).lineLimit(1)
                            }
                        }
                        .foregroundStyle(isOn ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                        .animation(Motion.quick, value: isOn)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(title(option))
                    .accessibilityValue(isLocked(option) ? "Pro" : "")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
