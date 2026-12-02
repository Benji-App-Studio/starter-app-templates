import SwiftUI

/// System, Light and Dark as three keys in a row (stacked at accessibility sizes).
struct AppearanceKeys: View {
    @Binding var selection: Appearance

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 3
        )
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            ForEach(Appearance.allCases) { appearance in
                SettingsChoiceKey(
                    label: appearance.title,
                    symbol: appearance.symbol,
                    isSelected: selection == appearance,
                    isStacked: !dynamicTypeSize.isAccessibilitySize
                ) {
                    selection = appearance
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
