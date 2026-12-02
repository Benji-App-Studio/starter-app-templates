import SwiftUI

/// The symbol picker: round sockets, the chosen one filled with the accent.
struct SymbolGrid: View {
    @Binding var selection: String

    private let columns = [GridItem(.adaptive(minimum: Theme.Size.symbolKey), spacing: Theme.Spacing.xs)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
            ForEach(HabitSymbols.all) { symbol in
                let isSelected = symbol.id == selection
                Button(symbol.name, systemImage: symbol.id) {
                    selection = symbol.id
                }
                .labelStyle(.iconOnly)
                .font(.body)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(width: Theme.Size.symbolKey, height: Theme.Size.symbolKey)
                .background(isSelected ? Theme.accent : Theme.sunken, in: .circle)
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: selection)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
