import SwiftUI

/// A 3 × 3 grid of icons, one selected.
struct SymbolGrid: View {
    let symbols: [String]
    @Binding var selection: String?
    var tint = Theme.accent

    var body: some View {
        EvenGrid(columns: 3) {
            ForEach(symbols, id: \.self) { symbol in
                Button {
                    selection = symbol
                } label: {
                    Image(systemName: symbol)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(selection == symbol ? tint : Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tile)
                        .selectionOutline(selection == symbol)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(symbol.replacingOccurrences(of: ".", with: " "))
                .accessibilityAddTraits(selection == symbol ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
