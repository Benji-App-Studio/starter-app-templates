import SwiftUI

/// The coloured alternatives, one at a time.
struct StrategyGrid: View {
    let options: [CravingStrategy]
    @Binding var selection: CravingStrategy?
    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(options) { option in
                Button {
                    selection = option
                } label: {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Image(systemName: option.symbol)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(option.tint)
                        Text(option.title)
                            .font(Theme.Typeface.labelStrong)
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.exploreArt, alignment: .topLeading)
                    .background(option.tint.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.control))
                    .selectionOutline(selection == option)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
