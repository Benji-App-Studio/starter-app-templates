import SwiftUI

/// A few options as cells on a steel track, the chosen one raised onto the table surface with its
/// label in ink: units, theme. Each cell is a button VoiceOver reads as selected or not.
struct ChoiceCells<Item: Identifiable & Hashable>: View {
    let items: [Item]
    @Binding var selection: Item
    let title: (Item) -> String

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(items) { item in
                let isSelected = item == selection
                Button { selection = item } label: {
                    Text(title(item))
                        .font(Theme.Typeface.label)
                        .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.label)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .background(isSelected ? Theme.surface : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                        .overlay {
                            if isSelected {
                                RoundedRectangle(cornerRadius: Theme.Radius.small)
                                    .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
