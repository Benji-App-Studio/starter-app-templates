import SwiftUI

/// Theme: system, light or dark, picked from a menu at the end of the row.
struct SettingsAppearanceGroup: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        SettingsGroup(title: "Appearance") {
            SettingsRowLayout(symbol: "circle.lefthalf.filled", title: "Theme", showsDivider: false) {
                // A menu with its own label, so the value and its symbol end on the same right edge
                // as every other row's value (a menu Picker pads itself inward).
                Menu {
                    Picker("Theme", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(model.appearance.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
            }
            // The row's title and the menu are one control for VoiceOver.
            .accessibilityRepresentation {
                Picker("Theme", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                }
            }
        }
    }
}
