import SwiftUI

/// The coloured alternatives, one at a time.
struct StrategyGrid: View {
    let options: [CravingStrategy]
    @Binding var selection: CravingStrategy?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        EvenGrid(columns: typeSize.isAccessibilitySize ? 1 : 2) {
            ForEach(options) { option in
                Button {
                    selection = option
                } label: {
                    ToolTile(title: option.title, symbol: option.symbol, tint: option.tint, isSelected: selection == option)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
