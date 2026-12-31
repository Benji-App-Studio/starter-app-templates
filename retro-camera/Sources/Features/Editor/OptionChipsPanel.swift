import SwiftUI

/// A row of square chips for a small set of choices (frames, crops, light).
struct OptionChipsPanel<Option: Hashable & Identifiable, Icon: View>: View {
    let options: [Option]
    @Binding var selection: Option
    let title: (Option) -> String
    let isLocked: (Option) -> Bool
    /// Called when the chosen option is tapped again (the light tool opens its amount).
    var onReselect: ((Option) -> Void)?
    @ViewBuilder let icon: (Option) -> Icon

    @Namespace private var shelf

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(options) { option in
                    let isOn = option == selection
                    Button {
                        if option == selection { onReselect?(option) } else { selection = option }
                    } label: {
                        VStack(spacing: Theme.Spacing.xxs) {
                            icon(option)
                            .frame(width: 60, height: 52)
                            .background(Theme.Darkroom.control, in: .rect(cornerRadius: Theme.Radius.control))
                            .overlay {
                                if isOn {
                                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                                        .strokeBorder(Theme.Darkroom.paper, lineWidth: 2)
                                        .matchedGeometryEffect(id: "shelf", in: shelf)
                                }
                            }
                            .overlay(alignment: .topTrailing) {
                                if isLocked(option) { ProBadge().offset(x: 4, y: -4) }
                            }
                            Text(title(option)).font(Theme.Typeface.label).lineLimit(1)
                        }
                        .foregroundStyle(isOn ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(title(option))
                    .accessibilityValue(isLocked(option) ? "Pro" : "")
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .animation(Motion.quick, value: selection)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
