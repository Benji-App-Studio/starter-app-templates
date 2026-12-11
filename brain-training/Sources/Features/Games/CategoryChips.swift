import SwiftUI

/// All, then one chip per skill. Filters the library.
struct CategoryChips: View {
    @Binding var selection: SkillCategory?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                chip(title: "All", symbol: "square.grid.2x2.fill", isOn: selection == nil, color: Theme.accent, ink: Theme.onAccent) {
                    selection = nil
                }
                ForEach(SkillCategory.allCases) { category in
                    chip(title: category.title, symbol: category.symbol, isOn: selection == category, color: category.tile, ink: .white) {
                        selection = selection == category ? nil : category
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollIndicators(.hidden)
        .motion(Motion.quick, value: selection)
    }

    private func chip(title: String, symbol: String, isOn: Bool, color: Color, ink: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(isOn ? ink : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(isOn ? color : Theme.surface, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isOn ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("chip-\(title)")
    }
}
